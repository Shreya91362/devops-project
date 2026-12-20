# Git Merge Conflict and Resolution

## 1. Objective

The objective of this activity was to demonstrate how Git identifies conflicting changes between branches and how developers can manually resolve them.

## 2. Branches Involved

- `main`
- `feature/deployment-summary`
- `feature/monitoring-summary`

## 3. File Involved

`docs/deployment-summary.md`

A documentation file was selected to demonstrate the conflict without affecting the application or server configuration.

## 4. Conflict Creation

Both feature branches were created from a common base containing the initial deployment summary.

The deployment-summary branch modified the deployment status to describe the successful production deployment using Gunicorn and Nginx.

The monitoring-summary branch modified the same line to describe automated monitoring and health checks.

The deployment-summary branch was merged into main through a pull request.

The updated main branch was then merged into the monitoring-summary branch using:

```bash
git checkout feature/monitoring-summary
git merge main
```

## 5. Error Encountered

Git reported the following error:

```text
Auto-merging docs/deployment-summary.md
CONFLICT (content): Merge conflict in docs/deployment-summary.md
Automatic merge failed; fix conflicts and then commit the result.
```

The conflict was identified using:

```bash
git status
cat docs/deployment-summary.md
```

## 6. Conflicting Content

```text
<<<<<<< HEAD
Deployment status: Automated monitoring and health checks are operational.
=======
Deployment status: Successfully deployed using Gunicorn and Nginx.

>>>>>>> main
```

## 7. Resolution Method

Both changes contained relevant information. Therefore, the manual resolution combined the deployment and monitoring descriptions into a single statement.

The resolved content was:

```text
Deployment status: Successfully deployed using Gunicorn and Nginx, with automated monitoring and health checks operational.
```

All conflict markers were removed.

The resolution commands were:

```bash
git add docs/deployment-summary.md
git commit -m "Resolve merge conflict by combining deployment and monitoring summaries"
```

## 8. Verification

The repository status and commit history were checked using:

```bash
git status
git log --oneline --graph --all -15
```

## 9. Learning Outcomes

- Understanding Git branching and merging.
- Identifying conflicting modifications.
- Understanding Git conflict markers.
- Manually resolving conflicting changes.
- Preserving relevant changes from both branches.
- Understanding the importance of version control in collaborative development.

## 10. Conclusion

The merge conflict exercise demonstrates how developers can manage conflicting changes through manual inspection and resolution while preserving relevant contributions from different branches.
