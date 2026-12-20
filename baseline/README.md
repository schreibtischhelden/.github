# Baseline check

`check-baseline.sh` is a copy of the `repo-baseline` checker. The `Baseline`
workflow template runs it against a repository (`--org-defaults`: files this
repository provides count as present). Run locally:

```sh
bash baseline/check-baseline.sh --org-defaults path/to/repo
```
