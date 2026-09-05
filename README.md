# commit-template-kit

A small commit-message template and validator for teams learning Git. It shows allowed scopes while you write and checks the subject before the commit is accepted.

## Quick start

```sh
git clone https://github.com/nstill1/commit-template-kit.git
cd commit-template-kit
./install.sh
git commit
```

The installer sets `commit.template` for the current repository only. Run it again after moving the checkout.

## Files

- `.gitmessage` - template shown by `git commit`
- `config/scopes.yml` - allowed scopes and short hints
- `validate-commit.sh` - subject checker
- `install.sh` - local git config helper
- `tests/run-tests.sh` - shell test runner

## Flags

`install.sh`

| Flag | Meaning |
| --- | --- |
| `-t, --template PATH` | use a different template file |
| `--unset` | remove the local `commit.template` value |
| `-h, --help` | print usage |

`validate-commit.sh`

| Argument | Meaning |
| --- | --- |
| `CONFIG` | YAML file with an `allowed` scope list |
| `MESSAGE_FILE` | file containing the commit message |

## Message format

```text
type(scope): summary
```

Allowed types: `feat`, `fix`, `docs`, `test`, `refactor`, `chore`, `build`, `ci`, `perf`.
Scopes come from `config/scopes.yml`. The summary must be 3-72 characters.

## Sample session

```sh
$ ./validate-commit.sh config/scopes.yml /tmp/msg
ok: feat(cli): add template flag

$ printf 'feat(web): add page\n' > /tmp/msg
$ ./validate-commit.sh config/scopes.yml /tmp/msg
unknown scope: web
```

## Exit codes

| Code | Meaning |
| --- | --- |
| `0` | message accepted |
| `1` | message rejected |
| `2` | bad arguments or missing file |

## Tests

```sh
./tests/run-tests.sh
```

The test runner writes temporary messages and checks accepted and rejected cases. It does not touch your git config.
