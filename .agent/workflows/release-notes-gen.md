---
trigger: explicit_call
description: Generate detailed technical release notes for the current version
category: tool
---

# Release Notes Generation Workflow

1. Run the release notes generator script for the current version:
// turbo

```bash
perl build/release_gen.pl
```

2. Verify synchronization without writing changes:
// turbo

```bash
perl build/release_gen.pl --check
```

1. Review the generated files in the `releases/` directory.
