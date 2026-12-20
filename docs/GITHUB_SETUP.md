# GitHub setup — owner-controlled

1. Extract the ZIP, open Terminal in the project root, run `npm test`.
2. Initialize Git:

```bash
git init -b main
git add .
git status
git commit -m "Initial MindGym Plus 4.1 development baseline"
```

If Git asks for identity, configure your own name/email (local repo configuration is enough).

3. Create an empty **private** GitHub repository named `mindgym-plus`. Do not add a generated README, license or gitignore when creating it. Public publication and license are the owner's later decision.
4. Add your actual remote URL and push:

```bash
git remote add origin https://github.com/YOUR_USERNAME/mindgym-plus.git
git push -u origin main
```

Authenticate through GitHub CLI or a configured Git credential manager; never place a token in the repository or paste it into coding-agent prompts. If you already use GitHub CLI, an alternative after the first commit is `gh repo create mindgym-plus --private --source=. --remote=origin --push`; don't also add another remote.

5. Develop each milestone on a branch, review the diff and run tests, then push that branch and review a pull request:

```bash
git switch -c milestone/m0-native-verification
# After reviewed changes:
npm test
git status
git diff
git add <reviewed-files>
git commit -m "Verify native Mac build and launch"
git push -u origin milestone/m0-native-verification
```

The included GitHub Actions workflow will run the configured tests on push/PR if enabled in your repository. A green workflow is not a substitute for physical Mac QA.
