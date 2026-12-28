# rulesets

Reusable GitHub repository ruleset JSON templates for branch and tag protection.

📋 **Overview**

`rulesets` provides reusable JSON templates you can use to configure repository-level protection rules for branches and tags. Use these templates as a starting point and customize them to match your organization's policies.

---

## Included files ✅

- `default-branch-protection.json` — Protects the default branch (e.g., `main`): changes must go through a pull request and be squash merged, and deletion and force pushes are blocked.
- `release-branch-protection.json` — Applies the same rules to `release/*` branches, but allows every merge method.
- `tag-protection.json` — Makes every tag immutable: tags can be created, but not moved or deleted.

The templates do not require status checks, signed commits, or approvals (except one for Copilot pull requests without a human collaborator), because those depend on the project. Add them in the GitHub UI after applying the templates.

---

## Quick start ✨

You need admin access to the target repository. Apply each template you want in one of two ways:

**GitHub UI**: download the file, then import it from Repository Settings → Rules → Rulesets → New ruleset → Import a ruleset.

**[GitHub CLI](https://cli.github.com/)**: replace `OWNER/REPO` with your repository, and the file name with the template you want. There is nothing to clone or download.

```bash
gh api repos/min0625/rulesets/contents/tag-protection.json -H "Accept: application/vnd.github.raw+json" | gh api repos/OWNER/REPO/rulesets --input -
```

Both ways create a new ruleset. To change it later, edit it in the GitHub UI. If the repository already has a ruleset with the same name, the command fails with `Name must be unique` and changes nothing.

---

## Updating the templates 🔄

Edit the rulesets of this repository in the GitHub UI, then export them and commit the result. The script needs the GitHub CLI and [`jq`](https://jqlang.org/).

```bash
scripts/export.sh
```

---

## Things to know 💡

- **Plans**: on GitHub Free, rulesets are only available in public repositories.
- **No bypass**: `bypass_actors` is empty, so the rules also apply to admins. Release tools that push directly to the default branch are blocked unless you add them to the bypass list.
- **Squash only**: the target repository must allow squash merging. If a project merges long-lived branches back into the default branch (e.g., Git Flow), also allow `merge` in its default branch ruleset.
- **Moving tags**: tags such as `v1`, `latest`, or `nightly` cannot be moved. If a project needs them (common for GitHub Actions), exclude them in its tag ruleset, e.g., `refs/tags/v[0-9]`.
- **Nested release branches**: `release/*` does not match `release/ios/1.0`. Use `refs/heads/release/**/*` to cover every level.

---

## License 🔒

This project is licensed under the **Apache License 2.0**. See the repository `LICENSE` file for the full license text and terms.
