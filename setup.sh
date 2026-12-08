#!/bin/bash
set -e  # Hentikan skrip jika ada error

# ============================================
# 1. Update sistem & install paket dasar
# ============================================
export DEBIAN_FRONTEND=noninteractive
apt update && apt upgrade -y

apt install -y apache2 php php-fpm php-ssh2 unzip python3-pip curl wget ca-certificates
service apache2 restart

# ============================================
# 2. Siapkan folder & file aplikasi
# ============================================
cd /var/www/html
mkdir -p test
cd test

# --- GANTI URL DI BAWAH dengan URL file Anda sendiri ---
# Contoh: wget -O method.zip "https://domain-anda.com/method.zip"
#         wget -O proxy.zip  "https://domain-anda.com/proxy.zip"
wget -O method.zip "https://github.com/Leocandra12/kelas/raw/refs/heads/main/method.zip"
wget -O proxy.zip  "https://github.com/Leocandra12/kelas/raw/refs/heads/main/proxy.zip"
unzip -o method.zip
unzip -o proxy.zip
chmod -R 777 *

# ============================================
# 3. Dependensi library sistem untuk Chrome
# ============================================
apt-get install -y \
  libatk1.0-0 libatk-bridge2.0-0 libnspr4 libnss3 libx11-xcb1 \
  libxcomposite1 libxrandr2 libgbm1 libasound2 libpangocairo-1.0-0 \
  libappindicator3-1 libatspi2.0-0 libgdk-pixbuf2.0-0 libxss1 libxtst6 \
  libxdamage1 libdbus-1-3 libcups2 libdrm2 libgtk-3-0 fonts-liberation \
  xdg-utils

# ============================================
# 4. Install Node.js via NVM
# ============================================
curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.1/install.sh | bash
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
nvm install 22.13.1
nvm use 22.13.1

# ============================================
# 5. Install dependensi npm
# ============================================
npm install random-useragent set-cookie-parser undici cloudscraper \
  puppeteer-extra puppeteer-extra-plugin-stealth axios node-fetch@2.0.0 \
  socks hpack user-agents cheerio colors puppeteer async \
  puppeteer-extra-plugin-anonymize-ua resemblejs http-proxy-agent \
  node-fetch-commonjs bytenode ssh2 gradient-string randomstring \
  http2-wrapper minimist header-generator puppeteer-real-browser

# ============================================
# 6. Install dependensi Python
# ============================================
pip3 install python-telegram-bot==20.7 py-cpuinfo psutil \
  aiohttp==3.12.15 aiohttp-socks==0.12.0

# ============================================
# 7. Install Xvfb & Google Chrome
# ============================================
apt-get install -y xvfb
wget -q https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb
apt install -y ./google-chrome-stable_current_amd64.deb
rm -f google-chrome-stable_current_amd64.deb

# Jalankan Xvfb di background
Xvfb :99 -screen 0 1024x768x16 &
export DISPLAY=:99

# Simpan env ke bashrc
{
  echo 'export DISPLAY=:99'
  echo 'export CHROME_PATH=/usr/bin/google-chrome-stable'
} >> ~/.bashrc
source ~/.bashrc

# ============================================
# 8. Install PM2 dan jalankan semua service
# ============================================
npm install -g pm2

cd /var/www/html/test

# --- app.py ada ---
pm2 start app.py --name scrape

# Autostart saat reboot (tanpa interaksi manual)
pm2 startup
pm2 save

echo "=== Setup selesai ==="