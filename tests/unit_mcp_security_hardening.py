"""
Security, timeout, bounded-request, and MCP 2024-11-05 SSE routing tests for build/mcp_server.py.
"""

import atexit
import hmac
import http.client
import json
import os
import shutil
import subprocess
import sys
import tempfile
import threading
import unittest
from http.server import ThreadingHTTPServer
from unittest import mock

_TEST_CACHE_DIR = tempfile.mkdtemp(prefix="mcp_sec_hardening_")
atexit.register(lambda: shutil.rmtree(_TEST_CACHE_DIR, ignore_errors=True))
os.environ["CACHE_DIR"] = _TEST_CACHE_DIR

import build.mcp_server as mcp_server  # noqa: E402


class TestMCPCredentialSafety(unittest.TestCase):
    def test_run_mysqltuner_cmd_uses_mysql_pwd_env_not_cli_pass(self):
        captured = {}

        def fake_run(args, capture_output=True, text=True, check=True, env=None, timeout=None, stdin=None):
            captured["args"] = list(args)
            captured["env"] = dict(env or {})
            captured["timeout"] = timeout
            captured["stdin"] = stdin
            return subprocess.CompletedProcess(args=args, returncode=0, stdout='{"ok": true}', stderr="")

        with tempfile.TemporaryDirectory() as tmpdir:
            orig_json = mcp_server.LATEST_JSON
            orig_html = mcp_server.LATEST_HTML
            orig_script = mcp_server.MYSQLTUNER_SCRIPT
            try:
                mcp_server.LATEST_JSON = os.path.join(tmpdir, "latest.json")
                mcp_server.LATEST_HTML = os.path.join(tmpdir, "latest.html")
                mcp_server.MYSQLTUNER_SCRIPT = os.path.abspath("mysqltuner.pl")
                with mock.patch.dict(
                    os.environ,
                    {
                        "DB_HOST": "db.internal",
                        "DB_PORT": "3306",
                        "DB_USER": "tuner",
                        "DB_PASSWORD": "s3cr3t!Password",
                    },
                    clear=False,
                ):
                    with mock.patch.object(mcp_server.subprocess, "run", side_effect=fake_run):
                        ok, out = mcp_server.run_mysqltuner_cmd()
            finally:
                mcp_server.LATEST_JSON = orig_json
                mcp_server.LATEST_HTML = orig_html
                mcp_server.MYSQLTUNER_SCRIPT = orig_script

        self.assertTrue(ok, out)
        self.assertNotIn("--pass", captured["args"])
        self.assertIn("--passenv", captured["args"])
        self.assertIn("MYSQL_PWD", captured["args"])
        self.assertEqual(captured["stdin"], subprocess.DEVNULL)
        self.assertFalse(any("s3cr3t!Password" in str(a) for a in captured["args"]))
        self.assertEqual(captured["env"].get("MYSQL_PWD"), "s3cr3t!Password")

    def test_run_db_query_uses_mysql_pwd_env_not_cli_dash_p(self):
        captured = {}

        def fake_run(args, capture_output=True, text=True, check=True, env=None, timeout=None, stdin=None):
            captured["args"] = list(args)
            captured["env"] = dict(env or {})
            captured["timeout"] = timeout
            captured["stdin"] = stdin
            return subprocess.CompletedProcess(args=args, returncode=0, stdout="1\n", stderr="")

        with mock.patch.dict(
            os.environ,
            {
                "DB_HOST": "127.0.0.1",
                "DB_PORT": "3306",
                "DB_USER": "root",
                "DB_PASSWORD": "my_secret_pw",
            },
            clear=False,
        ):
            with mock.patch.object(mcp_server.subprocess, "run", side_effect=fake_run):
                ok, out = mcp_server.run_db_query("SELECT 1")

        self.assertTrue(ok, out)
        self.assertFalse(any(str(a).startswith("-p") for a in captured["args"]))
        self.assertFalse(any("my_secret_pw" in str(a) for a in captured["args"]))
        self.assertEqual(captured["env"].get("MYSQL_PWD"), "my_secret_pw")


class TestMCPSqlSanitizerHardening(unittest.TestCase):
    def test_rejects_tablespace_and_rename_alter_operations(self):
        dangerous = [
            "ALTER TABLE app.orders DISCARD TABLESPACE",
            "ALTER TABLE app.orders DISCARD TABLESPACE;",
            "ALTER TABLE app.orders IMPORT TABLESPACE;",
            "ALTER TABLE app.orders DISCARD /* comment */ TABLESPACE;",
            "ALTER TABLE app.orders RENAME TO app.orders_evil;",
            "ALTER TABLE app.orders RENAME COLUMN id TO id2;",
            "RENAME TABLE app.orders TO app.orders_evil;",
        ]
        for stmt in dangerous:
            ok, reason, _ = mcp_server.sanitize_sql_statement(stmt)
            self.assertFalse(ok, f"Expected {stmt!r} to be rejected, got OK ({reason})")

    def test_rejects_stacked_semicolon_injections(self):
        stacked = [
            "SET GLOBAL slow_query_log = ON; DROP TABLE mysql.user;",
            "OPTIMIZE TABLE app.orders; ANALYZE TABLE app.orders;",
            "SET GLOBAL slow_query_log = ON; SET GLOBAL sort_buffer_size = 1048576",
            "SET GLOBAL slow_query_log = 'ON; DROP TABLE x'",
        ]
        for stmt in stacked:
            ok, reason, _ = mcp_server.sanitize_sql_statement(stmt)
            self.assertFalse(ok, f"Expected stacked statement {stmt!r} to be rejected, got OK ({reason})")

    def test_rejects_dangerous_set_global_directives(self):
        dangerous_vars = [
            "SET GLOBAL general_log_file = '/var/www/shell.php'",
            "SET GLOBAL slow_query_log_file = '/tmp/pwn.log'",
            "SET GLOBAL read_only = ON",
            "SET GLOBAL super_read_only = 1",
            "SET GLOBAL max_connections = 1",
            "SET GLOBAL max_connections = 200;",
            "SET @@GLOBAL.init_file = '/tmp/evil.sql'",
            "SET GLOBAL init_connect = 'SELECT 1'",
            "SET PERSIST plugin_dir = '/tmp/plugins'",
            "SET GLOBAL secure_file_priv = ''",
            "SET GLOBAL local_infile = ON",
            "SET GLOBAL slow_query_log = ON, general_log_file = '/tmp/x.log'",
            "SET GLOBAL sort_buffer_size = (SELECT 1048576)",
        ]
        for stmt in dangerous_vars:
            ok, reason, _ = mcp_server.sanitize_sql_statement(stmt)
            self.assertFalse(ok, f"Expected dangerous SET {stmt!r} to be rejected, got OK ({reason})")

    def test_allows_explicit_safe_tuning_parameters(self):
        safe = [
            "SET GLOBAL slow_query_log = ON",
            "SET GLOBAL innodb_buffer_pool_size = 1073741824;",
            "SET @@GLOBAL.sort_buffer_size = 2097152;",
            "SET PERSIST long_query_time = 2.5;",
            "SET GLOBAL binlog_format = 'ROW';",
            "SET GLOBAL replica_parallel_workers = 4;",
            "ALTER TABLE `app`.`orders` ENGINE=InnoDB;",
            "OPTIMIZE TABLE `app`.`orders`;",
            "ANALYZE TABLE `app`.`orders`;",
        ]
        for stmt in safe:
            ok, reason, cleaned = mcp_server.sanitize_sql_statement(stmt)
            self.assertTrue(ok, f"Expected safe statement {stmt!r} to pass, got: {reason}")
            self.assertNotIn(";", cleaned)


class TestMCPSubprocessTimeouts(unittest.TestCase):
    def test_run_mysqltuner_cmd_enforces_timeout_and_handles_timeout_expired(self):
        observed_timeout = {}

        def fake_run(args, **kwargs):
            observed_timeout["value"] = kwargs.get("timeout")
            raise subprocess.TimeoutExpired(cmd=args, timeout=observed_timeout["value"])

        with tempfile.TemporaryDirectory() as tmpdir:
            orig_json = mcp_server.LATEST_JSON
            orig_html = mcp_server.LATEST_HTML
            orig_script = mcp_server.MYSQLTUNER_SCRIPT
            try:
                mcp_server.LATEST_JSON = os.path.join(tmpdir, "latest.json")
                mcp_server.LATEST_HTML = os.path.join(tmpdir, "latest.html")
                mcp_server.MYSQLTUNER_SCRIPT = os.path.abspath("mysqltuner.pl")
                with mock.patch.dict(os.environ, {"MCP_SUBPROCESS_TIMEOUT": "15"}, clear=False):
                    with mock.patch.object(mcp_server.subprocess, "run", side_effect=fake_run):
                        res = mcp_server.handle_run_audit({})
            finally:
                mcp_server.LATEST_JSON = orig_json
                mcp_server.LATEST_HTML = orig_html
                mcp_server.MYSQLTUNER_SCRIPT = orig_script

        self.assertEqual(observed_timeout["value"], 15)
        self.assertTrue(res.get("isError"))
        self.assertIn("timeout", res["content"][0]["text"].lower())

    def test_run_db_query_enforces_timeout_and_returns_json_error(self):
        observed_timeout = {}

        def fake_run(args, **kwargs):
            observed_timeout["value"] = kwargs.get("timeout")
            raise subprocess.TimeoutExpired(cmd=args, timeout=observed_timeout["value"])

        with mock.patch.dict(os.environ, {"MCP_SUBPROCESS_TIMEOUT": "7"}, clear=False):
            with mock.patch.object(mcp_server.subprocess, "run", side_effect=fake_run):
                ok, msg = mcp_server.run_db_query("SELECT 1")

        self.assertEqual(observed_timeout["value"], 7)
        self.assertFalse(ok)
        payload = json.loads(msg)
        self.assertEqual(payload["error"], "timeout")
        self.assertIn("7s", payload["message"])


class TestMCPImportSafetyAndLazyCache(unittest.TestCase):
    def test_import_does_not_create_cache_dir_and_falls_back_when_unwritable(self):
        repo_root = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
        probe = "\n".join([
            "import os, tempfile, unittest.mock as m",
            "os.environ['CACHE_DIR'] = '/proc/1/nonexistent_mcp_cache'",
            "calls = []",
            "orig = os.makedirs",
            "def spy(p, *a, **kw):",
            "    calls.append(p)",
            "    return orig(p, *a, **kw)",
            "with m.patch('os.makedirs', side_effect=spy):",
            "    import build.mcp_server as s",
            "assert calls == [], f'makedirs called at import time: {calls}'",
            "fallback = s.ensure_cache_dir()",
            "assert fallback.startswith(tempfile.gettempdir()), f'unexpected fallback: {fallback}'",
            "assert s.load_state() == {'applied': []}",
            "print('IMPORT_OK')",
        ])
        res = subprocess.run(
            [sys.executable, "-c", probe],
            cwd=repo_root,
            capture_output=True,
            text=True,
            timeout=15,
            check=False,
        )
        self.assertEqual(res.returncode, 0, res.stdout + res.stderr)
        self.assertIn("IMPORT_OK", res.stdout)


class TestMCPSSEServerSecurityAndRouting(unittest.TestCase):
    def setUp(self):
        with mcp_server.MCPSSEHandler.sessions_lock:
            mcp_server.MCPSSEHandler.sessions.clear()
        self.server = ThreadingHTTPServer(("127.0.0.1", 0), mcp_server.MCPSSEHandler)
        self.server.daemon_threads = True
        self.port = self.server.server_address[1]
        self.thread = threading.Thread(target=self.server.serve_forever, daemon=True)
        self.thread.start()

    def tearDown(self):
        with mcp_server.MCPSSEHandler.sessions_lock:
            for q in mcp_server.MCPSSEHandler.sessions.values():
                q.put(None)
            mcp_server.MCPSSEHandler.sessions.clear()
        self.server.shutdown()
        self.server.server_close()
        self.thread.join(timeout=2)

    def test_constant_time_auth_enforces_bearer_token(self):
        orig_compare = hmac.compare_digest
        compare_calls = []

        def spy_compare(a, b):
            compare_calls.append((a, b))
            return orig_compare(a, b)

        with mock.patch.dict(os.environ, {"MCP_AUTH_TOKEN": "super-secret-token"}, clear=False):
            with mock.patch.object(mcp_server.hmac, "compare_digest", side_effect=spy_compare):
                conn = http.client.HTTPConnection("127.0.0.1", self.port, timeout=5)
                conn.request("GET", "/health")
                r_missing = conn.getresponse()
                r_missing.read()
                self.assertEqual(r_missing.status, 401)

                conn.request("GET", "/health", headers={"Authorization": "Bearer wrong-token"})
                r_bad = conn.getresponse()
                r_bad.read()
                self.assertEqual(r_bad.status, 401)

                conn.request("GET", "/health", headers={"Authorization": "Bearer super-secret-token"})
                r_ok = conn.getresponse()
                r_ok.read()
                self.assertEqual(r_ok.status, 200)
                conn.close()

        self.assertGreaterEqual(len(compare_calls), 2)

    def test_post_content_length_bounds_return_400_and_413(self):
        conn = http.client.HTTPConnection("127.0.0.1", self.port, timeout=5)
        try:
            # Invalid non-numeric Content-Length -> 400
            conn.putrequest("POST", "/message")
            conn.putheader("Content-Length", "not-an-int")
            conn.endheaders()
            r_invalid = conn.getresponse()
            r_invalid.read()
            self.assertEqual(r_invalid.status, 400)
        finally:
            conn.close()

        conn = http.client.HTTPConnection("127.0.0.1", self.port, timeout=5)
        try:
            # Negative Content-Length -> 400
            conn.putrequest("POST", "/message")
            conn.putheader("Content-Length", "-10")
            conn.endheaders()
            r_neg = conn.getresponse()
            r_neg.read()
            self.assertEqual(r_neg.status, 400)
        finally:
            conn.close()

        conn = http.client.HTTPConnection("127.0.0.1", self.port, timeout=5)
        try:
            # Oversized Content-Length -> 413
            oversized = str(mcp_server.MAX_POST_BODY_BYTES + 1)
            conn.putrequest("POST", "/message")
            conn.putheader("Content-Length", oversized)
            conn.endheaders()
            r_large = conn.getresponse()
            r_large.read()
            self.assertEqual(r_large.status, 413)
        finally:
            conn.close()

    def test_mcp_2024_11_05_sse_session_routing_and_sync_fallback(self):
        # 1. Open GET /sse stream and read endpoint event with sessionId
        sse_conn = http.client.HTTPConnection("127.0.0.1", self.port, timeout=5)
        sse_conn.request("GET", "/sse")
        sse_resp = sse_conn.getresponse()
        self.assertEqual(sse_resp.status, 200)
        self.assertEqual(sse_resp.getheader("Content-Type"), "text/event-stream")

        endpoint_lines = []
        while True:
            line = sse_resp.fp.readline().decode("utf-8")
            endpoint_lines.append(line)
            if line == "\n" or line == "":
                break
        endpoint_block = "".join(endpoint_lines)
        self.assertIn("event: endpoint", endpoint_block)
        self.assertIn("data: /message?sessionId=", endpoint_block)
        session_id = endpoint_block.split("sessionId=")[1].strip()
        self.assertTrue(len(session_id) > 0)

        # 2. POST /message?sessionId=<id> returns 202 Accepted and pushes event: message to SSE stream
        post_conn = http.client.HTTPConnection("127.0.0.1", self.port, timeout=5)
        req_payload = json.dumps({"jsonrpc": "2.0", "method": "initialize", "id": "sse-init-1"})
        post_conn.request(
            "POST",
            f"/message?sessionId={session_id}",
            body=req_payload,
            headers={"Content-Type": "application/json"},
        )
        post_resp = post_conn.getresponse()
        post_resp.read()
        self.assertEqual(post_resp.status, 202)

        msg_lines = []
        while True:
            line = sse_resp.fp.readline().decode("utf-8")
            msg_lines.append(line)
            if line == "\n" or line == "":
                break
        msg_block = "".join(msg_lines)
        self.assertIn("event: message", msg_block)
        data_line = [ln for ln in msg_lines if ln.startswith("data: ")][0]
        rpc_data = json.loads(data_line[len("data: "):])
        self.assertEqual(rpc_data["id"], "sse-init-1")
        self.assertEqual(rpc_data["result"]["protocolVersion"], "2024-11-05")

        # 3. Unknown or empty sessionId returns 404
        for bad_path in ("/message?sessionId=nonexistent-session-id", "/message?sessionId="):
            post_conn.request(
                "POST",
                bad_path,
                body=req_payload,
                headers={"Content-Type": "application/json"},
            )
            unknown_resp = post_conn.getresponse()
            unknown_resp.read()
            self.assertEqual(unknown_resp.status, 404, f"Expected 404 for {bad_path}")

        # 4. Synchronous POST /message without sessionId preserves HTTP 200 JSON response
        post_conn.request(
            "POST",
            "/message",
            body=json.dumps({"jsonrpc": "2.0", "method": "tools/list", "id": "sync-1"}),
            headers={"Content-Type": "application/json"},
        )
        sync_resp = post_conn.getresponse()
        sync_body = json.loads(sync_resp.read().decode("utf-8"))
        self.assertEqual(sync_resp.status, 200)
        self.assertEqual(sync_body["id"], "sync-1")
        self.assertIn("tools", sync_body["result"])

        post_conn.close()
        sse_conn.close()


class TestMCPRollbackAllowlist(unittest.TestCase):
    def test_apply_and_rollback_reject_disallowed_variable_name(self):
        orig_ro = mcp_server.READ_ONLY
        try:
            mcp_server.READ_ONLY = False
            res_apply = mcp_server.handle_apply_recommendation({
                "statement": "SET GLOBAL slow_query_log = ON",
                "variable_name": "general_log_file",
            })
            self.assertTrue(res_apply.get("isError"))
            self.assertIn("allowlist", res_apply["content"][0]["text"].lower())

            with mock.patch.object(
                mcp_server,
                "load_state",
                return_value={
                    "applied": [
                        {"id": "999", "variable_name": "read_only", "old_value": "OFF"}
                    ]
                },
            ):
                res_rb = mcp_server.handle_rollback_recommendation({"statement_id": "999"})
            self.assertTrue(res_rb.get("isError"))
            self.assertIn("allowlist", res_rb["content"][0]["text"].lower())

            # Failed/timed-out baseline lookup must abort before mutating DB or state.json
            with mock.patch.object(
                mcp_server,
                "run_db_query",
                return_value=(False, json.dumps({"error": "timeout", "message": "Database query timed out after 7s."})),
            ) as mock_query, mock.patch.object(mcp_server, "save_state") as mock_save:
                res_abort = mcp_server.handle_apply_recommendation({
                    "statement": "SET GLOBAL slow_query_log = ON",
                    "variable_name": "slow_query_log",
                })
            self.assertTrue(res_abort.get("isError"))
            self.assertIn("Baseline capture failed", res_abort["content"][0]["text"])
            self.assertEqual(mock_query.call_count, 1)
            mock_save.assert_not_called()
        finally:
            mcp_server.READ_ONLY = orig_ro


if __name__ == "__main__":
    unittest.main()
