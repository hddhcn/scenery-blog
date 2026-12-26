#!/usr/bin/env bash
# 山水之间 · 风景博客一键交互式安装脚本
# 适用：Ubuntu 20.04 / 22.04 / 24.04 / 26.04（Nginx 静态站，无需数据库）
# 用法：sudo bash scenery-blog.sh
set -u

SITE_NAME="scenery-blog"
WEB_ROOT="/var/www/${SITE_NAME}"
NGINX_AVAIL="/etc/nginx/sites-available/${SITE_NAME}"
NGINX_ENABLED="/etc/nginx/sites-enabled/${SITE_NAME}"
CONF_FILE="${WEB_ROOT}/.scenery-blog.conf"

C_SKY=$'\033[36m'; C_LEAF=$'\033[32m'; C_SUN=$'\033[33m'
C_FLOWER=$'\033[35m'; C_RIVER=$'\033[34m'; C_BOLD=$'\033[1m'; C_RESET=$'\033[0m'

banner() {
  clear 2>/dev/null || true
  printf "${C_SUN}                    \\  |  /${C_RESET}\n"
  printf "${C_SUN}                  --  (o)  --        ${C_SKY}~  ~   ~${C_RESET}\n"
  printf "${C_SUN}                    /  |  \\${C_RESET}\n"
  printf "${C_LEAF}               /\\            /\\${C_RESET}\n"
  printf "${C_LEAF}              /  \\    /\\    /  \\      ${C_FLOWER}*  *${C_RESET}\n"
  printf "${C_LEAF}             / /\\ \\  /  \\  / /\\ \\${C_RESET}\n"
  printf "${C_LEAF}            /_/  \\_\\/____\\/_/  \\_\\${C_RESET}\n"
  printf "${C_RIVER}          ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~ ~${C_RESET}\n"
  printf "${C_BOLD}${C_LEAF}        山 水 之 间 · 风 景 博 客${C_RESET}\n"
  printf "${C_SKY}        ─────────────────────────────${C_RESET}\n"
}

pause() { printf "\n${C_SUN}按任意键返回菜单...${C_RESET}"; read -rsn1 _ 2>/dev/null || true; echo; }

confirm() {
  local ans
  printf "${C_SUN}%s 输入 Y 确认，输入 N 或直接回车放弃 [y/N] ${C_RESET}" "$1"
  read -r ans || ans=""
  case "$ans" in [Yy]|[Yy][Ee][Ss]) return 0 ;; *) echo "已放弃。"; return 1 ;; esac
}

need_root() {
  if [ "$(id -u)" -ne 0 ]; then
    printf "${C_FLOWER}此功能需要 root 权限，请用 sudo bash %s 重新运行。${C_RESET}\n" "$0"
    return 1
  fi
}

esc_sed() { printf '%s' "$1" | sed 's/[&|\\]/\\&/g'; }
esc_html() { printf '%s' "$1" | sed 's/&/\&amp;/g; s/</\&lt;/g; s/>/\&gt;/g; s/"/\&quot;/g'; }

# ---------- 生成风景博客首页 ----------
gen_index() { # $1=标题 $2=作者 $3=副标题
  local title author subtitle
  title="$(esc_sed "$(esc_html "$1")")"; author="$(esc_sed "$(esc_html "$2")")"; subtitle="$(esc_sed "$(esc_html "$3")")"
  mkdir -p "$WEB_ROOT"
  cat > "${WEB_ROOT}/index.html" <<'HTML'
<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>__TITLE__</title>
<style>
  *{margin:0;padding:0;box-sizing:border-box}
  body{font-family:"PingFang SC","Microsoft YaHei",sans-serif;color:#234;background:#f4f8f5;line-height:1.7}
  header{position:relative;overflow:hidden;background:linear-gradient(180deg,#bfe3f2 0%,#e8f6ee 55%,#cfe8d8 100%);text-align:center;padding:64px 20px 0}
  header h1{font-size:44px;letter-spacing:8px;color:#17563a}
  header p{color:#3d6b52;margin:10px 0 26px;letter-spacing:2px}
  nav{margin-bottom:30px}
  nav a{color:#17563a;text-decoration:none;margin:0 14px;font-weight:600}
  nav a:hover{color:#e08a2e}
  .hero{display:block;width:100%;max-width:1100px;margin:0 auto}
  main{max-width:1100px;margin:36px auto;padding:0 20px}
  .grid{display:grid;grid-template-columns:repeat(auto-fit,minmax(240px,1fr));gap:22px}
  .card{background:#fff;border-radius:14px;overflow:hidden;box-shadow:0 4px 18px rgba(23,86,58,.10)}
  .thumb{height:150px}
  .t1{background:linear-gradient(180deg,#ffd98a,#ff9e6b 55%,#7fb069)}
  .t2{background:linear-gradient(180deg,#a8d8ea,#5b9bd5 60%,#2e6f8e)}
  .t3{background:linear-gradient(180deg,#f6c177,#d95d39 60%,#7a2e2e)}
  .t4{background:linear-gradient(180deg,#1b2a4a,#3d5a80 60%,#98c1d9)}
  .card .body{padding:18px}
  .card h2{font-size:20px;color:#17563a;margin-bottom:6px}
  .meta{font-size:13px;color:#8aa79a;margin-bottom:8px}
  .card p{font-size:15px;color:#456}
  section.about{background:#fff;border-radius:14px;padding:28px;margin-top:30px;box-shadow:0 4px 18px rgba(23,86,58,.10)}
  section.about h2{color:#17563a;margin-bottom:10px}
  footer{text-align:center;color:#7d9b8a;padding:34px 20px;font-size:14px}
</style>
</head>
<body>
<header>
  <h1>__TITLE__</h1>
  <p>__SUBTITLE__</p>
  <nav><a href="#">首页</a><a href="#posts">游记</a><a href="#about">关于</a></nav>
  <svg class="hero" viewBox="0 0 1100 300" xmlns="http://www.w3.org/2000/svg" role="img" aria-label="山水风景">
    <circle cx="880" cy="70" r="42" fill="#ffb84d"/>
    <polygon points="0,300 260,90 520,300" fill="#5b9e77"/>
    <polygon points="300,300 560,60 820,300" fill="#3d7d5a"/>
    <polygon points="620,300 880,110 1100,300" fill="#2c5f46"/>
    <polygon points="512,108 560,60 608,108 578,96 560,112 542,96" fill="#ffffff"/>
    <path d="M0,282 Q140,262 280,282 T560,282 T840,282 T1100,282 L1100,300 L0,300 Z" fill="#5b9bd5" opacity="0.75"/>
  </svg>
</header>
<main>
  <div class="grid" id="posts">
    <article class="card"><div class="thumb t1"></div><div class="body">
      <h2>云海日出</h2><div class="meta">山巅 · 清晨</div>
      <p>天未亮便登上山顶，云海在脚下翻涌，第一缕阳光把群山染成金色。</p></div></article>
    <article class="card"><div class="thumb t2"></div><div class="body">
      <h2>湖光山色</h2><div class="meta">湖畔 · 午后</div>
      <p>湖面平静如镜，青山倒映水中，偶有白鹭掠过，惊起一圈涟漪。</p></div></article>
    <article class="card"><div class="thumb t3"></div><div class="body">
      <h2>枫林晚照</h2><div class="meta">枫谷 · 黄昏</div>
      <p>夕阳穿过层层枫叶，整片山谷像燃起温柔的火，风一吹便落英缤纷。</p></div></article>
    <article class="card"><div class="thumb t4"></div><div class="body">
      <h2>雪山星空</h2><div class="meta">雪原 · 夜晚</div>
      <p>银河横贯天际，雪山在星光下泛着微蓝的光，寂静得能听见心跳。</p></div></article>
  </div>
  <section class="about" id="about">
    <h2>关于这个博客</h2>
    <p>这里记录 __AUTHOR__ 走过的山川湖海。愿每一次出发，都能遇见好风景；愿每一次归来，心里都装着一片山水。</p>
  </section>
</main>
<footer>__TITLE__ · 由 __AUTHOR__ 用心经营 · 青山不改，绿水长流</footer>
</body>
</html>
HTML
  sed -i "s|__TITLE__|${title}|g; s|__AUTHOR__|${author}|g; s|__SUBTITLE__|${subtitle}|g" "${WEB_ROOT}/index.html"
  chown -R www-data:www-data "$WEB_ROOT" 2>/dev/null || true
  chmod 644 "${WEB_ROOT}/index.html"
}

save_conf() { # $1=标题 $2=作者 $3=副标题 $4=域名 $5=端口 $6=HTTPS(1/0)
  mkdir -p "$WEB_ROOT"
  # 用 %q 转义写入，标题/作者含空格（如英文名）或特殊字符时 load_conf 才能正确读回
  {
    printf 'TITLE=%q\n' "$1"
    printf 'AUTHOR=%q\n' "$2"
    printf 'SUBTITLE=%q\n' "$3"
    printf 'DOMAIN=%q\n' "$4"
    printf 'PORT=%q\n' "$5"
    printf 'HTTPS=%q\n' "${6:-0}"
  } > "$CONF_FILE"
  chmod 600 "$CONF_FILE"
}

load_conf() {
  TITLE="山水之间"; AUTHOR="博主"; SUBTITLE="记录山川湖海，收藏四季风景"; DOMAIN=""; PORT="80"; HTTPS="0"
  if [ -r "$CONF_FILE" ]; then
    # shellcheck disable=SC1090
    . "$CONF_FILE"
  fi
}

# ---------- 启用 HTTPS（Let's Encrypt 免费证书，自动续期）----------
# 申请前核对 DNS：Let's Encrypt 优先走 IPv6（AAAA），AAAA 指错或本机没监听 IPv6 都会验证失败（404/连接失败）
check_dns_for_https() { # $1=域名；发现明显不一致时警告并询问是否继续
  local domain="$1" a_list aaaa_list pub4 pub6 ip lip ok
  a_list="$(getent ahostsv4 "$domain" 2>/dev/null | awk '{print $1}' | sort -u)"
  aaaa_list="$(getent ahostsv6 "$domain" 2>/dev/null | awk '{print $1}' | sort -u)"
  pub4="$(curl -4 -s --max-time 5 https://icanhazip.com 2>/dev/null || true)"
  pub6="$(curl -6 -s --max-time 5 https://icanhazip.com 2>/dev/null || true)"
  echo "DNS 核对：${domain}"
  echo "  A 记录：${a_list:-无}    本机公网 IPv4：${pub4:-未知}"
  echo "  AAAA 记录：${aaaa_list:-无}    本机公网 IPv6：${pub6:-无/未知}"
  if [ -n "$aaaa_list" ]; then
    ok=0
    # AAAA 与本机任一全局 IPv6 地址一致即算对（出站走 WARP/代理时 curl 探到的公网 IPv6 可能不同）
    local local6
    local6="$(ip -6 addr show scope global 2>/dev/null | awk '/inet6/{split($2,a,"/"); print a[1]}')"
    for ip in $aaaa_list; do
      [ -n "$pub6" ] && [ "$ip" = "$pub6" ] && ok=1
      for lip in $local6; do [ "$ip" = "$lip" ] && ok=1; done
    done
    if [ "$ok" != "1" ]; then
      printf "${C_FLOWER}⚠ 域名的 AAAA（IPv6）记录与本机公网 IPv6 不一致。${C_RESET}\n"
      echo "   Let's Encrypt 验证时优先走 IPv6，AAAA 指到别的机器会返回 404 导致申请失败。"
      echo "   请先二选一：把 AAAA 改成本机公网 IPv6（${pub6:-本机无公网 IPv6}），或删除 AAAA 只留 A 记录；"
      echo "   同时确认云防火墙/安全组放行 IPv6 的 80/443 端口。改完等 DNS 生效再重跑。"
      confirm "仍要继续申请吗？" || return 1
    fi
  fi
  if [ -n "$a_list" ] && [ -n "$pub4" ]; then
    ok=0
    for ip in $a_list; do [ "$ip" = "$pub4" ] && ok=1; done
    if [ "$ok" != "1" ]; then
      printf "${C_FLOWER}⚠ 域名的 A 记录与本机公网 IPv4（${pub4}）不一致，验证可能失败。${C_RESET}\n"
      echo "   若域名在 Cloudflare 开了代理（橙色云朵），A 记录显示的是 Cloudflare IP，可先改仅 DNS（灰色云朵）。"
      confirm "仍要继续申请吗？" || return 1
    fi
  fi
  return 0
}

enable_https() { # $1=域名；成功返回 0
  local domain="$1" code
  echo
  printf "${C_SKY}🔒 正在为 %s 申请 Let's Encrypt 免费证书并启用 HTTPS...${C_RESET}\n" "$domain"
  echo "前提：域名已解析到本服务器公网 IP，云防火墙/安全组已放行 80 和 443 端口。"
  check_dns_for_https "$domain" || { echo "已取消证书申请，博客仍可通过 HTTP 访问。"; return 1; }
  if ! command -v certbot >/dev/null 2>&1; then
    echo "未检测到 Certbot，正在安装..."
    apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y certbot python3-certbot-nginx \
      || { printf "${C_FLOWER}Certbot 安装失败，博客仍可通过 HTTP 访问。${C_RESET}\n"; return 1; }
  fi
  systemctl enable --now certbot.timer 2>/dev/null || true
  # 先自测验证路径：往 .well-known 放测试文件，用域名（优先 IPv6）取回来
  local test_dir="${WEB_ROOT}/.well-known/acme-challenge" test_body
  mkdir -p "$test_dir"
  echo "scenery-blog-ok" > "${test_dir}/ping"
  chown -R www-data:www-data "${WEB_ROOT}/.well-known" 2>/dev/null || true
  test_body="$(curl -6 -s --max-time 10 "http://${domain}/.well-known/acme-challenge/ping" 2>/dev/null || true)"
  if [ "$test_body" = "scenery-blog-ok" ]; then
    echo "验证路径自测通过（IPv6 可达且文件正确）。"
  else
    printf "${C_FLOWER}⚠ 验证路径自测未通过：http://${domain}/.well-known/acme-challenge/ping 返回「${test_body:-空}」。${C_RESET}\n"
    echo "   说明 IPv6 请求没落到博客站点（可能默认站点拦截、防火墙未放行 IPv6 80，或有其它服务占用）。"
    echo "   可先在服务器执行：nginx -T | grep -E 'listen|server_name' 和 ss -tlnp | grep ':80' 排查。"
    confirm "仍要继续申请吗？" || { echo "已取消证书申请，博客仍可通过 HTTP 访问。"; return 1; }
  fi
  # 用 webroot 验证（文件放博客目录）+ nginx 安装器写 SSL 配置，避免 nginx 验证器选错站点
  if certbot run --authenticator webroot --installer nginx -w "$WEB_ROOT" -d "$domain" \
       --non-interactive --agree-tos \
       --register-unsafely-without-email --redirect --keep-until-expiring; then
    nginx -t && { systemctl reload nginx 2>/dev/null || service nginx reload 2>/dev/null || true; }
    code="$(curl -s -o /dev/null -w '%{http_code}' --max-time 10 \
      --resolve "${domain}:443:127.0.0.1" "https://${domain}/" 2>/dev/null || echo 000)"
    printf "${C_LEAF}✅ HTTPS 已启用，可直接访问：https://%s${C_RESET}\n" "$domain"
    echo "   HTTP 会自动跳转到 HTTPS；证书由 certbot.timer 自动续期，无需手动操作。"
    if [ "$code" = "200" ]; then
      echo "   本地验证 https://${domain}/ 返回 200。"
    else
      echo "   本地验证返回 ${code}（可能 DNS 尚未生效或防火墙未放行 443，请稍后在浏览器打开确认）。"
    fi
    return 0
  else
    printf "${C_FLOWER}❌ HTTPS 证书申请失败，博客仍可通过 HTTP 访问。常见原因：${C_RESET}\n"
    echo "   1) 域名还没解析到本服务器公网 IP，或 DNS 刚改还没生效（等几分钟再重跑安装）"
    echo "   2) 云防火墙/安全组没放行 80 / 443 端口"
    echo "   3) 域名在 Cloudflare 开了代理（橙色云朵），验证可能被拦，可先改成仅 DNS（灰色云朵）"
    echo "   4) 域名有 AAAA（IPv6）记录但没指向本机：Let's Encrypt 优先走 IPv6，会拿到 404；把 AAAA 改对或删掉"
    echo "   排查后重新运行本脚本选 1 即可再次申请，不会重复签发已有证书。"
    return 1
  fi
}

# ---------- 1 安装博客 ----------
install_blog() {
  need_root || return
  load_conf
  local title author subtitle domain port server_name https ans
  printf "博客标题 [%s]: " "$TITLE"; read -r title; title="${title:-$TITLE}"
  printf "作者名字 [%s]: " "$AUTHOR"; read -r author; author="${author:-$AUTHOR}"
  printf "副标题 [%s]: " "$SUBTITLE"; read -r subtitle; subtitle="${subtitle:-$SUBTITLE}"
  printf "域名（留空则用服务器 IP 访问）[%s]: " "${DOMAIN:-无}"; read -r domain; domain="${domain:-$DOMAIN}"
  printf "端口 [80]: "; read -r port; port="${port:-80}"
  case "$port" in ''|*[!0-9]*) echo "端口必须是数字。"; return ;; esac
  if [ "$port" -lt 1 ] || [ "$port" -gt 65535 ]; then echo "端口范围 1-65535。"; return; fi
  https=0
  if [ -n "$domain" ]; then
    case "$domain" in *[!A-Za-z0-9.-]*|.*|*.) echo "域名格式不正确。"; return ;; esac
    printf "是否启用 HTTPS（免费证书+自动续期，可直接访问 https://%s）[Y/n]: " "$domain"
    read -r ans
    case "$ans" in [Nn]|[Nn][Oo]) https=0 ;; *) https=1 ;; esac
    if [ "$https" = "1" ] && [ "$port" != "80" ]; then
      echo "HTTPS 证书验证需要 80 端口，启用后通过 443 访问（https://${domain} 不带端口号）。"
      if confirm "把端口改为 80 并启用 HTTPS 吗？（选 N 则只用 HTTP 的 ${port} 端口）"; then
        port=80
      else
        https=0
      fi
    fi
  fi

  echo
  echo "将安装：标题《${title}》 作者 ${author}"
  if [ "$https" = "1" ]; then
    echo "访问方式：https://${domain}（HTTP 自动跳转 HTTPS）   网站目录：${WEB_ROOT}"
  else
    echo "访问方式：${domain:-服务器IP}:${port}   网站目录：${WEB_ROOT}"
  fi
  if [ -f "${WEB_ROOT}/index.html" ]; then
    echo "检测到已安装过，继续将覆盖首页（旧首页自动备份）。"
  fi
  confirm "确认安装吗？" || return

  if ! command -v nginx >/dev/null 2>&1; then
    echo "未检测到 Nginx，正在安装..."
    apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y nginx || { echo "Nginx 安装失败。"; return; }
  fi

  if [ -f "${WEB_ROOT}/index.html" ]; then
    cp -a "${WEB_ROOT}/index.html" "${WEB_ROOT}/index.html.bak-$(date +%Y%m%d-%H%M%S)"
  fi
  gen_index "$title" "$author" "$subtitle"
  save_conf "$title" "$author" "$subtitle" "$domain" "$port" 0

  if [ -n "$domain" ]; then server_name="$domain"; else server_name="_"; fi
  # 本机有 IPv6 时同时监听 IPv6：域名有 AAAA 时 Let's Encrypt 优先走 IPv6，
  # 只监听 IPv4 会让验证请求落到默认站点返回 404
  local listen6=""
  if ip -6 addr show scope global 2>/dev/null | grep -q 'inet6'; then
    listen6="    listen [::]:${port};"
  fi
  cat > "$NGINX_AVAIL" <<EOF
server {
    listen ${port};
${listen6}
    server_name ${server_name};
    root ${WEB_ROOT};
    index index.html;
    location / {
        try_files \$uri \$uri/ =404;
    }
    # Let's Encrypt 验证文件放行（下面的隐藏文件拦截不能挡住它）
    location ^~ /.well-known/acme-challenge/ {
        allow all;
        try_files \$uri =404;
    }
    # 配置文件与首页备份不对外提供
    location ~ /\. { deny all; }
    location ~ \.bak- { deny all; }
}
EOF
  ln -sf "$NGINX_AVAIL" "$NGINX_ENABLED"
  # 80 端口安装时移除默认站点：它带 default_server，IPv6 验证请求可能落到它上面返回 404
  if [ "$port" = "80" ] && [ -e /etc/nginx/sites-enabled/default ]; then
    rm -f /etc/nginx/sites-enabled/default
    echo "已移除 Nginx 默认站点，避免与博客冲突。"
  fi

  if nginx -t; then
    systemctl enable --now nginx 2>/dev/null || service nginx start 2>/dev/null || true
    systemctl reload nginx 2>/dev/null || service nginx reload 2>/dev/null || true
    local ip
    ip="$(curl -4 -s --max-time 5 https://icanhazip.com 2>/dev/null || hostname -I 2>/dev/null | awk '{print $1}')"
    printf "\n${C_LEAF}🎉 风景博客安装完成！${C_RESET}\n"
    if [ "$https" = "1" ]; then
      if enable_https "$domain"; then
        save_conf "$title" "$author" "$subtitle" "$domain" "$port" 1
      else
        echo "访问地址（HTTP）：http://${domain}"
        echo "提醒：域名需先解析到本服务器公网 IP（${ip:-未知}），云防火墙/安全组需放行 80 和 443 端口。"
      fi
    elif [ -n "$domain" ]; then
      echo "访问地址：http://${domain}$([ "$port" != "80" ] && echo ":${port}")"
      echo "提醒：域名需先解析到本服务器公网 IP（${ip:-未知}），云防火墙/安全组需放行 ${port} 端口。"
    else
      echo "访问地址：http://${ip:-服务器IP}$([ "$port" != "80" ] && echo ":${port}")"
      echo "提醒：云防火墙/安全组需放行 ${port} 端口。"
    fi
    echo "网站文件：${WEB_ROOT}/index.html（可直接编辑换成自己的文章）"
  else
    printf "${C_FLOWER}Nginx 配置测试失败，请检查上方报错；博客文件已生成在 %s。${C_RESET}\n" "$WEB_ROOT"
  fi
}

# ---------- 2 查看状态 ----------
blog_status() {
  load_conf
  printf "\n${C_BOLD}${C_SKY}🏔 博客状态${C_RESET}\n"
  if [ -f "${WEB_ROOT}/index.html" ]; then
    echo "  已安装：标题《${TITLE}》 作者 ${AUTHOR}"
    echo "  域名：${DOMAIN:-无（IP 访问）}  端口：${PORT}  HTTPS：$([ "${HTTPS:-0}" = "1" ] && echo "已启用 https://${DOMAIN}" || echo 未启用)"
    echo "  首页文件：${WEB_ROOT}/index.html"
  else
    echo "  尚未安装（菜单选 1 安装）。"
  fi
  if command -v nginx >/dev/null 2>&1; then
    echo "  Nginx：$(nginx -v 2>&1 | sed 's/nginx version: //')，状态 $(systemctl is-active nginx 2>/dev/null || echo 未知)"
  else
    echo "  Nginx：未安装"
  fi
}

# ---------- 3 修改标题/作者 ----------
edit_blog() {
  need_root || return
  if [ ! -f "${WEB_ROOT}/index.html" ]; then echo "尚未安装，请先选菜单 1。"; return; fi
  load_conf
  local title author subtitle
  printf "新标题 [%s]: " "$TITLE"; read -r title; title="${title:-$TITLE}"
  printf "新作者 [%s]: " "$AUTHOR"; read -r author; author="${author:-$AUTHOR}"
  printf "新副标题 [%s]: " "$SUBTITLE"; read -r subtitle; subtitle="${subtitle:-$SUBTITLE}"
  confirm "将用新标题重新生成首页（旧首页自动备份，你手动改过的内容会丢失），继续吗？" || return
  cp -a "${WEB_ROOT}/index.html" "${WEB_ROOT}/index.html.bak-$(date +%Y%m%d-%H%M%S)"
  gen_index "$title" "$author" "$subtitle"
  save_conf "$title" "$author" "$subtitle" "$DOMAIN" "$PORT" "${HTTPS:-0}"
  printf "${C_LEAF}已更新，刷新浏览器即可看到新标题。${C_RESET}\n"
}

# ---------- 4 卸载博客 ----------
uninstall_blog() {
  need_root || return
  if [ ! -f "${WEB_ROOT}/index.html" ] && [ ! -e "$NGINX_AVAIL" ]; then
    echo "未检测到已安装的风景博客。"; return
  fi
  printf "${C_FLOWER}将删除博客文件 %s 和 Nginx 站点配置（不卸载 Nginx 本身，HTTPS 证书保留在 /etc/letsencrypt，重装可复用）。${C_RESET}\n" "$WEB_ROOT"
  confirm "确认卸载吗？" || return
  rm -f "$NGINX_ENABLED" "$NGINX_AVAIL"
  rm -rf "$WEB_ROOT"
  if command -v nginx >/dev/null 2>&1 && nginx -t 2>/dev/null; then
    systemctl reload nginx 2>/dev/null || service nginx reload 2>/dev/null || true
  fi
  printf "${C_LEAF}已卸载。青山不改，后会有期。${C_RESET}\n"
}

menu() {
  banner
  printf "  ${C_LEAF}1)${C_RESET} 🏯  筑台迎客 · 一键安装风景博客\n"
  printf "  ${C_LEAF}2)${C_RESET} 🏔  山中一览 · 查看博客状态\n"
  printf "  ${C_SUN}3)${C_RESET} ✏️  题字留名 · 修改标题/作者\n"
  printf "  ${C_FLOWER}4)${C_RESET} 🍂  归隐山林 · 卸载博客\n"
  printf "  ${C_LEAF}0)${C_RESET} 🚪  掩门而去 · 退出\n"
  printf "${C_SKY}        ─────────────────────────────${C_RESET}\n"
}

main() {
  while true; do
    menu
    printf "${C_BOLD}请选择 [0-4]: ${C_RESET}"
    local choice
    read -r choice || break
    case "$choice" in
      1) install_blog; pause ;;
      2) blog_status; pause ;;
      3) edit_blog; pause ;;
      4) uninstall_blog; pause ;;
      0) printf "\n${C_LEAF}青山不改，绿水长流，后会有期。${C_RESET}\n"; break ;;
      *) printf "${C_FLOWER}无效选择，请输入 0-4。${C_RESET}\n"; sleep 1 ;;
    esac
  done
}

main "$@"
