# Backups

This repository no longer defines any application-level backup workflow.

It provisions a base Docker host only, so backup strategy starts once you choose and install a workload. Follow that workload’s own persistence and backup guidance rather than assuming this repository manages it.

## What This Means

- Hetzner VM backups or snapshots can help with disaster recovery, but they are not a substitute for workload-aware backups.
- Docker images are replaceable; your application data and configuration are the parts that need deliberate backup planning.
- Once you install a workload, decide on persistence paths and backup retention based on its documentation and your own risk tolerance.

## Recommended Next Step

Once your workload is installed, document:

- which host paths contain durable state
- how to back them up safely
- how to restore them
- how often to copy backups off the VM
