# Asif SiddiqSoft — Official Website

> Enterprise AI, Machine Learning & Software Development Company  
> 🌐 Website: [asifsiddiqsoft.com](https://asifsiddiqsoft.com)  
> 📧 Email: info@asifsiddiqsoft.com

---

## 📁 Project Structure

```
asif-siddiqsoft/
├── index.html          ← Main homepage (all sections)
├── css/
│   └── style.css       ← All styles & responsive design
├── js/
│   └── main.js         ← Interactions, animations, form
├── images/             ← Add your images here
├── pages/              ← Add extra pages here
└── README.md
```

---

## 🚀 Step-by-Step: Push to GitHub & Deploy Live

### STEP 1 — Install Required Tools

#### Install Git
- **Windows**: Download from https://git-scm.com/download/win → Install with default options
- **Mac**: Open Terminal → run: `xcode-select --install`
- **Linux**: `sudo apt install git`

Verify: `git --version`

#### Install VS Code (optional, for editing)
- Download from https://code.visualstudio.com

---

### STEP 2 — Create a GitHub Account
1. Go to https://github.com
2. Click **Sign up** → create account
3. Verify your email

---

### STEP 3 — Create a New GitHub Repository
1. Log into GitHub
2. Click the **+** icon (top right) → **New repository**
3. Repository name: `asif-siddiqsoft` (or your preferred name)
4. Set to **Public**
5. **Do NOT** check "Add README" (we have our own)
6. Click **Create repository**
7. Copy the repository URL (looks like: `https://github.com/YOUR_USERNAME/asif-siddiqsoft.git`)

---

### STEP 4 — Set Up Git on Your Computer

Open Terminal (Mac/Linux) or Git Bash (Windows):

```bash
git config --global user.name "Your Name"
git config --global user.email "your@email.com"
```

---

### STEP 5 — Initialize and Push Your Website

Navigate to your project folder, then run these commands **one by one**:

```bash
# 1. Go into the project folder
cd asif-siddiqsoft

# 2. Initialize git
git init

# 3. Add all files
git add .

# 4. Create first commit
git commit -m "Initial commit: Asif SiddiqSoft website"

# 5. Set main branch
git branch -M main

# 6. Connect to your GitHub repo (replace YOUR_USERNAME)
git remote add origin https://github.com/YOUR_USERNAME/asif-siddiqsoft.git

# 7. Push to GitHub
git push -u origin main
```

When prompted, enter your GitHub username and password (or Personal Access Token).

---

### STEP 6 — Enable GitHub Pages (Free Hosting!)

1. Go to your repository on GitHub
2. Click **Settings** tab
3. Scroll down to **Pages** (left sidebar)
4. Under **Source**, select: `Deploy from a branch`
5. Branch: `main` | Folder: `/ (root)`
6. Click **Save**
7. Wait 1–3 minutes
8. Your site will be live at:  
   `https://YOUR_USERNAME.github.io/asif-siddiqsoft/`

---

### STEP 7 — Connect Your Custom Domain (asifsiddiqsoft.com)

#### In GitHub Pages Settings:
1. Under **Custom domain**, type: `asifsiddiqsoft.com`
2. Click **Save**
3. Check **Enforce HTTPS** ✓

#### In Your Domain Registrar (GoDaddy/Namecheap/etc.):
Add these DNS records:

| Type | Name | Value |
|------|------|-------|
| A | @ | 185.199.108.153 |
| A | @ | 185.199.109.153 |
| A | @ | 185.199.110.153 |
| A | @ | 185.199.111.153 |
| CNAME | www | YOUR_USERNAME.github.io |

DNS changes take 24–48 hours to propagate.

---

## 🔄 How to Update Your Website Later

After making any changes to files:

```bash
git add .
git commit -m "Update: describe what you changed"
git push
```

GitHub Pages will automatically redeploy within ~2 minutes.

---

## 📧 Setting Up Real Contact Form (Free)

The form currently shows a success message. To receive real emails:

### Option A — Formspree (easiest, free)
1. Go to https://formspree.io → Sign up free
2. Create a new form → copy your form ID
3. In `index.html`, find `<form id="contact-form"` and add:
   `action="https://formspree.io/f/YOUR_FORM_ID"` `method="POST"`
4. Remove the JavaScript form handler in `main.js`
5. Emails go directly to info@asifsiddiqsoft.com

### Option B — EmailJS (free, no redirect)
1. Go to https://www.emailjs.com → Sign up free
2. Connect your Gmail or Outlook
3. Add their SDK to index.html and configure with your keys

---

## 🎨 Customizing the Website

### Change Company Info
Edit `index.html` and search/replace:
- `Asif SiddiqSoft` → your company name
- `info@asifsiddiqsoft.com` → your email
- `asifsiddiqsoft.com` → your domain
- Stats numbers (150+, 98%, 12 years, 40+)

### Change Colors
Edit `css/style.css` at the top (`:root` section):
```css
--primary: #0a2463;    /* Dark navy blue */
--accent: #e63946;     /* Red accent */
--accent2: #00b4d8;    /* Cyan accent */
```

### Add Images
Place images in the `/images/` folder and reference them in HTML:
```html
<img src="images/your-image.jpg" alt="Description" />
```

---

## 🛠 Tools Summary

| Tool | Purpose | Link |
|------|---------|------|
| Git | Version control | https://git-scm.com |
| GitHub | Code hosting | https://github.com |
| GitHub Pages | Free web hosting | Included with GitHub |
| VS Code | Code editor | https://code.visualstudio.com |
| Formspree | Contact form emails | https://formspree.io |
| Google Fonts | Typography | Already included |

---

## 📞 Support

For questions about this website:  
📧 **info@asifsiddiqsoft.com**  
🌐 **asifsiddiqsoft.com**

---

© 2025 Asif SiddiqSoft. All rights reserved.
