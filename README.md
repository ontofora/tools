# tools

The tools ontofora is built with, side by side: [template](https://github.com/ontofora/template), [qms](https://github.com/ontofora/qms) and [factory](https://github.com/ontofora/factory). This repository is for changes that touch more than one of them; each also works on its own.

[meta](https://github.com/gitkb/meta) reads `.meta.yaml` and does the rest. With [mise](https://mise.jdx.dev/getting-started.html) activated in your shell:

```sh
git clone https://github.com/ontofora/tools.git && cd tools
mise trust && mise install
meta git update                                         # Clones the repositories.
meta git pull --ff-only                                 # Brings them up to date.
meta git worktree create <name> --repo qms --repo template  # One change, on a branch in each.
```

The `meta-*` skills in `.agents/skills` are of the same version as `meta`. After `mise upgrade`, install them again with `npx skills add "gitkb/meta#v<version>"`.

`./protect-main.sh` sets the rules on GitHub that no file in a repository can: who may merge and release, and what `main` needs. An administrator runs it again after a change, or with the name of a new repository.

`git clean -ffdx` here deletes the repositories, unpushed work included.
