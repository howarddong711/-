#!/bin/bash

# 电影节排片表生成器部署脚本
# 使用方法: ./deploy.sh <服务器IP> <用户名> <域名>

if [ "$#" -ne 3 ]; then
    echo "用法: $0 <服务器IP> <用户名> <域名>"
    echo "例如: $0 123.456.789.0 root example.com"
    exit 1
fi

SERVER_IP=$1
USERNAME=$2
DOMAIN=$3

echo "开始部署电影节排片表生成器到 $SERVER_IP..."

# 创建远程目录
echo "在服务器上创建目录..."
ssh $USERNAME@$SERVER_IP "mkdir -p /var/www/film-schedule"

# 上传文件
echo "上传项目文件到服务器..."
scp -r app.py index.html requirements.txt $USERNAME@$SERVER_IP:/var/www/film-schedule/

# 在服务器上安装依赖
echo "在服务器上安装依赖..."
ssh $USERNAME@$SERVER_IP "cd /var/www/film-schedule && pip3 install -r requirements.txt"

# 创建上传目录
echo "创建上传目录..."
ssh $USERNAME@$SERVER_IP "mkdir -p /var/www/film-schedule/uploads"

# 配置Nginx
echo "配置Nginx..."
ssh $USERNAME@$SERVER_IP "cat > /etc/nginx/sites-available/film-schedule << 'EOL'
server {
    listen 80;
    server_name $DOMAIN;

    location / {
        proxy_pass http://127.0.0.1:5000;
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
    }

    location /uploads {
        alias /var/www/film-schedule/uploads;
    }
}
EOL"

# 启用Nginx配置
echo "启用Nginx配置..."
ssh $USERNAME@$SERVER_IP "ln -sf /etc/nginx/sites-available/film-schedule /etc/nginx/sites-enabled/ && nginx -t && systemctl restart nginx"

# 配置Gunicorn服务
echo "配置Gunicorn服务..."
ssh $USERNAME@$SERVER_IP "cat > /etc/systemd/system/film-schedule.service << 'EOL'
[Unit]
Description=Gunicorn instance to serve film schedule application
After=network.target

[Service]
User=www-data
Group=www-data
WorkingDirectory=/var/www/film-schedule
Environment=\"PATH=/usr/local/bin\"
ExecStart=/usr/local/bin/gunicorn --workers 3 --bind 127.0.0.1:5000 app:app

[Install]
WantedBy=multi-user.target
EOL"

# 启动服务
echo "启动服务..."
ssh $USERNAME@$SERVER_IP "systemctl daemon-reload && systemctl start film-schedule && systemctl enable film-schedule"

# 配置HTTPS（可选）
read -p "是否配置HTTPS? (y/n): " configure_https
if [ "$configure_https" = "y" ]; then
    echo "配置HTTPS..."
    ssh $USERNAME@$SERVER_IP "apt install -y certbot python3-certbot-nginx && certbot --nginx -d $DOMAIN --non-interactive --agree-tos --email admin@$DOMAIN"
fi

echo "部署完成！"
echo "您的网站现在应该可以通过 http://$DOMAIN 访问了" 