# rulesets

Reusable GitHub repository ruleset JSON templates for branch and tag protection.

📋 **Overview**

`rulesets` provides reusable JSON templates you can use to configure repository-level protection rules for branches and tags. Use these templates as a starting point and customize them to match your organization's policies.

---

## Apply the rulesets ✨

Pick the rulesets you need, copy the command, and replace `OWNER/REPO` with your repository. There is nothing to clone or download, but you need the [GitHub CLI](https://cli.github.com/) and admin access to the repository.

### Default branch

Protects the default branch (e.g., `main`): changes must go through a pull request and be squash merged, and deletion and force pushes are blocked.

```bash
gh api repos/min0625/rulesets/contents/default-branch-protection.json -H "Accept: application/vnd.github.raw+json" | gh api repos/OWNER/REPO/rulesets --input -
```

### Release branches

Protects `release/*` branches with the same rules as the default branch, but allows every merge method.

```bash
gh api repos/min0625/rulesets/contents/release-branch-protection.json -H "Accept: application/vnd.github.raw+json" | gh api repos/OWNER/REPO/rulesets --input -
```

### Tags

Makes every tag immutable: tags can be created, but not moved or deleted.

```bash
gh api repos/min0625/rulesets/contents/tag-protection.json -H "Accept: application/vnd.github.raw+json" | gh api repos/OWNER/REPO/rulesets --input -
```

### Optional: repository settings

These are repository settings rather than rulesets, so they are not part of the JSON files.

Delete the source branch when a pull request is merged. Branches merged earlier are not deleted.

```bash
gh repo edit OWNER/REPO --delete-branch-on-merge
```

Use only the pull request title as the default squash commit message, instead of listing every commit.

```bash
gh repo edit OWNER/REPO --enable-squash-merge --squash-merge-commit-message pr-title
```

Always offer the "Update branch" button when a pull request is behind its base branch.

```bash
gh repo edit OWNER/REPO --allow-update-branch
```

### After applying

- If the repository already has a ruleset with the same name, the command fails with `Name must be unique` and changes nothing.
- To change a ruleset later, edit it in the GitHub UI.
- The rulesets do not require status checks, signed commits, or approvals, because those depend on the project. Add them in the GitHub UI if you need them.

### Without the GitHub CLI

Download the JSON file ([default branch](default-branch-protection.json), [release branches](release-branch-protection.json), or [tags](tag-protection.json)), then import it from Repository Settings → Rules → Rulesets → New ruleset → Import a ruleset.

---

## Updating the templates 🔄

Edit the rulesets of this repository in the GitHub UI, export the ones you changed, and replace the JSON files here with the exported ones.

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
