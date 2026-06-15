# SMTN - cPanel Deployment Guide

## 📦 Deployment Package
**File:** `smtn-cpanel-deploy.zip` (107 files)

## 🗄️ Database Setup (cPanel → MySQL Databases)

1. **Create Database:**
   - Database name: `tare6139_smtn`
   - Username: `tare6139_weslatech`
   - Password: `M@ssil2020`

2. **Import Schema:**
   - Go to cPanel → **phpMyAdmin**
   - Select database `tare6139_smtn`
   - Import `SMTN_Database_tare6139_smtn.sql` (from project root)

## 📁 File Upload (cPanel → File Manager)

1. **Upload `smtn-cpanel-deploy.zip`** to `public_html/`
2. **Extract** the zip file in `public_html/`
3. **Verify structure:**
   ```
   public_html/
   ├── index.html          (landing page)
   ├── .htaccess           (rewrite rules)
   ├── assets/             (logos, images)
   ├── css/                (styles)
   ├── js/                 (frontend JS)
   ├── app/                (dashboard PWA)
   │   ├── dashboard.html
   │   ├── css/app.css
   │   └── js/app.js
   └── backend/            (Node.js API)
       ├── server.js
       ├── package.json
       ├── .env            ← RENAME .env.production to .env
       ├── config/
       ├── controllers/
       ├── routes/
       ├── services/
       ├── models/
       └── ...
   ```

## ⚙️ Backend Configuration

1. **Rename `.env.production` to `.env`** in `public_html/backend/`
2. **Verify `.env` contains:**
   ```env
   DB_HOST=localhost
   DB_PORT=3306
   DB_NAME=tare6139_smtn
   DB_USER=tare6139_weslatech
   DB_PASSWORD=M@ssil2020
   NODE_ENV=production
   PORT=5000
   JWT_SECRET=your-secure-random-secret-change-this
   CORS_ORIGIN=http://smtn.weslatech.net
   ```

3. **Generate secure JWT_SECRET:**
   ```bash
   node -e "console.log(require('crypto').randomBytes(64).toString('hex'))"
   ```

## 🚀 Node.js App Setup (cPanel → Setup Node.js App)

1. **Create Application:**
   - App Root: `public_html/backend`
   - Application URL: `smtn.weslatech.net/api`
   - Startup File: `server.js`
   - Node.js Version: 18+ (or 16+)
   - Environment: Production

2. **Environment Variables** (in Node.js App setup):
   - Copy all variables from `.env` file

3. **Install Dependencies:**
   - Click **Run NPM Install** in cPanel Node.js App interface
   - Or SSH: `cd public_html/backend && npm install --production`

4. **Restart App** after install

## 🔧 Apache Configuration

The `.htaccess` in `public_html/` handles:
- SPA routing (fallback to index.html)
- Blocks access to backend/ and dot files
- Security headers

**For API subdomain/path:** If using `smtn.weslatech.net/api` → Node.js App handles this.

## ✅ Post-Deployment Checklist

- [ ] Database imported successfully
- [ ] `.env.production` renamed to `.env` in backend/
- [ ] JWT_SECRET changed to secure random value
- [ ] `npm install --production` completed in backend/
- [ ] Node.js App restarted in cPanel
- [ ] Visit `http://smtn.weslatech.net` - landing page loads
- [ ] Visit `http://smtn.weslatech.net/app/dashboard.html` - dashboard loads
- [ ] Test API: `http://smtn.weslatech.net/api/health` (if endpoint exists)
- [ ] Test login/registration flow

## 🔒 Security Notes

1. **Change JWT_SECRET** immediately after first deploy
2. **Restrict CORS_ORIGIN** to your exact domain
3. **Enable SSL** in cPanel (Let's Encrypt)
4. **Update API_URL** in frontend to use HTTPS after SSL

## 📞 Support

If issues:
1. Check Node.js App logs in cPanel
2. Check browser console for frontend errors
3. Verify database connection in `.env`
4. Ensure all npm dependencies installed