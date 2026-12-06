# Agent integration
1. Obtain a private-repo checkout using your own authorized Git credentials. Use scripts/install-light.sh with an approved full commit SHA.
2. Run python3 scripts/validate_skills.py in the checkout.
3. From the toolkit run: python3 scripts/install-agent-bridge.py --project /path/to/app --toolkit /path/to/toolkit --agent codex
4. For Claude or Cursor select claude or cursor. The script writes a small router in .agents/skills, .claude/skills or .cursor/skills respectively; discovery behavior depends on installed agent version and settings. Restart/reload and verify skill discovery explicitly.
5. For generic agents, read AGENTS.md directly and invoke python3 scripts/select_skills.py 'rtl buttons' from the toolkit.
Do not commit absolute-path bridge files into shared repositories without reviewing local path disclosure. Never store tokens in skill files. The private archive is not required for runtime.

