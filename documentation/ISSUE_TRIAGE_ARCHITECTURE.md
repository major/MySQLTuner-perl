# Autonomous Issue Triage Architecture (Canonical Pointer)

The autonomous issue triage subsystem lives in [build/issue_triage/](../build/issue_triage/triage_orchestrator.py) and follows the **6-Module Subsystem Architecture** with **Maintainer Shield** enforcement (`triage:maintainer-review`).

## Authoritative Documentation and Verification

| Topic | Canonical Location |
| :--- | :--- |
| AI agent and MCP subsystem overview | [AI Agent and MCP Subsystem Architecture](../docs/04-explanation/architecture-overview/ai-agent-architecture.md) |
| Architectural design decisions and deep dives | [Explanation Overview](../docs/04-explanation/index.md) |
| CLI options, environment variables, and scripts | [CLI Options and Environment](../docs/03-reference/cli-and-scripts/cli-options.md) |
| QA traceability matrix and specification rules | [Quality and Testing Guide](QUALITY_AND_TESTING.md) |

## Verification Command

```bash
make test-triage
```
