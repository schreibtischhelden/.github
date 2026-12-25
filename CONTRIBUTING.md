# Contributing

Thank you for your interest in the projects of
[Schreibtischhelden](https://github.com/schreibtischhelden). Contributions of
all kinds are welcome: bug reports, ideas, documentation, translations and
code.

These guidelines apply to every repository in the organization that has no
`CONTRIBUTING.md` of its own. Where a repository has one, or its README
describes how to build and test it, those details take precedence.

By taking part, you agree to follow our
[code of conduct](https://github.com/schreibtischhelden/.github/blob/main/CODE_OF_CONDUCT.md).

## Before you start

- **Security issues** must be reported privately, see the
  [security policy](https://github.com/schreibtischhelden/.github/blob/main/SECURITY.md).
- **Bugs and feature requests**: search existing issues first, then open a new
  issue in the repository concerned.
- **Larger changes**: please open an issue (or a discussion, where the
  repository has them) before you start, so that we can agree on the approach.
  This avoids wasted work on both sides.

## Workflow

1. Fork the repository and create a branch from its default branch.
2. Make your change. Keep each pull request focused on a single concern.
3. Add or update tests and documentation where it makes sense.
4. Run the checks described in the repository's README or workflows.
5. Open a pull request against the default branch and fill in the template.
6. Make sure all required checks pass.

## Commit messages and pull request titles

We use [Conventional Commits 1.0.0](https://www.conventionalcommits.org/en/v1.0.0/).
Some repositories generate release notes from these messages.

```text
<type>(<scope>): <description>

[optional body]

[optional footer]
```

| Type       | When to use                                         |
| ---------- | --------------------------------------------------- |
| `feat`     | A new feature or capability                         |
| `fix`      | A bug fix                                           |
| `docs`     | Documentation changes only                          |
| `style`    | Formatting, whitespace, no logic change             |
| `refactor` | Code restructuring, no feature change, no bug fix   |
| `test`     | Adding or updating tests                            |
| `chore`    | Build process, tooling, dependency updates          |
| `perf`     | Performance improvement                             |
| `ci`       | CI/CD pipeline changes                              |
| `revert`   | Reverts a previous commit                           |

Rules:

- The scope is optional and names the affected module, component or area.
- The description is lower case, in the imperative mood, without a trailing
  full stop, and the whole first line stays under 72 characters.
- Breaking changes add `!` after the type or scope and a `BREAKING CHANGE:`
  footer.

Examples:

```text
feat(forms): support select fields
fix: keep the last valid configuration on a parse error
docs(readme): describe the Docker volumes
feat(api)!: rename the configuration file

BREAKING CHANGE: `config.json` is now `settings.json`
```

## Signed commits

Signed commits are required. Please sign your commits with an SSH or GPG key
that is registered as a signing key in your GitHub account, so that GitHub
shows them as *Verified*. Unsigned commits are not merged. See GitHub's guide on
[signing commits](https://docs.github.com/en/authentication/managing-commit-signature-verification/signing-commits).

## GitHub Actions

If you change workflows:

- Pin every action to a full-length commit SHA and add the version as a
  comment, for example `actions/checkout@<sha> # v7.0.1`.
- Declare `permissions:` explicitly and grant only what the job needs.

## Style

- Write documentation, code comments, commit messages and pull requests in
  English, unless the repository is written in another language.
- Follow the formatting and linting rules of the repository; the checks will
  tell you if something is off.

## License

There is no contributor license agreement and no sign-off is required. By
contributing, you agree that your contribution is licensed under the license
of the repository you contribute to.
