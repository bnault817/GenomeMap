# Get Your Project Pushing to Git (Step-by-Step)

Your local Git is already set up (one commit, remotes for GitHub and Soma). The usual problem is the **GitHub repo doesn’t exist yet** or the URL is wrong. Follow these steps in order.

---

## Step 1: Create the repo on GitHub (do this first)

1. Open: **https://github.com/new**
2. **Repository name:** `GenomeMap` (must match the URL you use below).
3. **Public** or **Private** — your choice.
4. **Do not** check "Add a README", ".gitignore", or "License" (you already have files).
5. Click **Create repository**.

---

## Step 2: Use the correct GitHub URL

If your GitHub username is **not** `bnault817`, or the repo name is different, fix the remote:

```bash
cd /Users/bnault/Documents/Salesforce/Cursor-Projects/MIFamilyFinder/GenomeMap
git remote set-url origin https://github.com/YOUR_USERNAME/GenomeMap.git
```

Replace `YOUR_USERNAME` with your real GitHub username. If the repo has a different name, use that instead of `GenomeMap`.

---

## Step 3: Commit any local changes and push

Run these in your project folder:

```bash
cd /Users/bnault/Documents/Salesforce/Cursor-Projects/MIFamilyFinder/GenomeMap

# Stage and commit
git add .
git commit -m "Update project"

# Push to GitHub (you may be asked to sign in)
git push -u origin main
```

If you use Soma as well:

```bash
git push -u soma main
```

---

## If you still get "Repository not found"

- **Create the repo:** Step 1 is required. Push only works after the repo exists.
- **Same account:** Sign in to GitHub in the browser with the same account that owns the repo. Git uses your stored credentials.
- **Repo name:** The name on GitHub must match the URL (e.g. `GenomeMap` → `.../GenomeMap.git`).
- **Private repo:** You must be logged in with a user that has access.

---

## Check your remotes

```bash
git remote -v
```

You should see:

- `origin` → your GitHub repo URL  
- `soma` → your Soma URL (if you use it)

---

## One-time: Sign in to GitHub from the terminal (macOS)

If Git keeps asking for credentials or push fails with "not found":

1. Install GitHub CLI (optional but helpful): https://cli.github.com/
2. Or use HTTPS and when prompted, sign in in the browser or use a **Personal Access Token** (Settings → Developer settings → Personal access tokens) instead of your password.

Once the repo exists on GitHub and the `origin` URL is correct, the commands in Step 3 are enough to push.
