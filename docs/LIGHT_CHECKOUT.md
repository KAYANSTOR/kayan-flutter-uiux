# Lightweight checkout
The existing upstream archive is preserved and not loaded by default by the agent. Run scripts/install-light.sh with the approved full commit SHA. Git authentication is required for the private repository. Sparse checkout and partial clone avoid fetching most archive blobs; actual transfer size depends on Git server support and must be measured rather than promised. To retrieve a specific archive later: git sparse-checkout add upstream/forui. No history rewrite or source deletion is performed.

See [agent integration](AGENT_INTEGRATION.md) for local discovery.
