# GitHub Upload Guide

## 1. Create Repository

Create a new GitHub repository named:

```text
GaitGuard-AI
```

## 2. Open Terminal in Project Folder

```powershell
cd GaitGuard-AI
```

## 3. Initialize Git

```powershell
git init
git add .
git commit -m "Initial GaitGuard AI release"
```

## 4. Connect Remote Repository

```powershell
git branch -M main
git remote add origin https://github.com/YOUR_USERNAME/GaitGuard-AI.git
git push -u origin main
```

## 5. Update Later

```powershell
git add .
git commit -m "Update project"
git push
```

## Do Not Upload

- `.env`
- private keys
- keystore files
- build folders
- local.properties
