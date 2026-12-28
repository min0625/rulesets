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

Either import a file in the GitHub UI (Repository Settings → Rules → Rulesets → New ruleset → Import a ruleset), or use the script. The script needs the [GitHub CLI](https://cli.github.com/), [`jq`](https://jqlang.org/), and admin access to the target repository.

```bash
# Preview which rulesets would be created or updated
scripts/apply.sh --dry-run owner/repo

# Apply every template
scripts/apply.sh owner/repo

# Apply only one template
scripts/apply.sh owner/repo tag-protection.json
```

A ruleset with the same name and target in that repository is **overwritten**; other rulesets are left alone.

---

## Updating the templates 🔄

Edit the rulesets of this repository in the GitHub UI, then export them and commit the result:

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
