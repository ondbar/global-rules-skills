# Git workflow

Two patterns. A repository names its pattern in AGENTS.md. With nothing stated, use trunk-based development.

Make the changes and show the diff. Commit only after the user says ok or approve, or the same request already says to commit. Push, open a pull request, merge, cut a release, or tag only when the user asks.

## Trunk-based development

Work and commit on the current master or main. When the user says to push, push that branch to the remote. When the user says the build is stable and names a version, create `release/<version>` from the current master or main so a later patch has a branch to land on.

## Branches and pull requests

Create a new branch for the work and commit there. When the user says to commit and create a PR, push that branch and open the pull request. Review and the merge to master or main happen on GitHub or that repository's host. When the user says the build is stable and names a version, tag the current master or main as `v<version>` so a later patch has a revision to branch from.

An explicit request for a pull request uses a new branch for that request even on a trunk-based repository.
