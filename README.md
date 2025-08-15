# 电影节排片表生成器

这是一个简单的电影节排片表生成器网站，允许用户上传头像、输入标题和行程安排，生成美观的排片表。

## 功能特点

- 上传头像
- 自定义标题
- 输入行程安排
- 生成美观的排片表

## 本地开发

1. 安装依赖：
   ```
   pip install -r requirements.txt
   ```

2. 运行应用：
   ```
   python app.py
   ```

3. 访问网站：
   打开浏览器，访问 http://localhost:5000

## 阿里云部署指南

### 1. 准备阿里云服务器

- 购买阿里云ECS服务器（推荐Ubuntu 20.04或CentOS 8）
- 配置安全组，开放80和443端口
- 获取服务器公网IP

### 2. 连接服务器

使用SSH连接到您的服务器：
```
ssh root@您的服务器IP
```

### 3. 安装必要软件

#### Ubuntu系统：
```
apt update
apt install -y python3 python3-pip nginx
```

#### CentOS系统：
```
yum update
yum install -y python3 python3-pip nginx
```

### 4. 上传项目文件

使用SCP或SFTP工具将项目文件上传到服务器：
```
scp -r ./* root@您的服务器IP:/var/www/film-schedule/
```

### 5. 安装项目依赖

```
cd /var/www/film-schedule/
pip3 install -r requirements.txt
```

### 6. 配置Nginx

创建Nginx配置文件：
```
nano /etc/nginx/sites-available/film-schedule
```

添加以下内容：
```
server {
    listen 80;
    server_name 183874.xyz;

    location / {
        proxy_pass http://127.0.0.1:5000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }

    location /uploads {
        alias /var/www/film-schedule/uploads;
    }
}
```

启用配置：
```
ln -s /etc/nginx/sites-available/film-schedule/etc/nginx/sites-enabled/
nginx -t
systemctl restart nginx
```

### 7. 配置Gunicorn服务

创建服务文件：
```
nano /etc/systemd/system/film-schedule.service
```

添加以下内容：
```
[Unit]
Description=Gunicorn instance to serve film schedule application
After=network.target

[Service]
User=www-data
Group=www-data
WorkingDirectory=/var/www/film-schedule
Environment="PATH=/var/www/film-schedule/venv/bin"
ExecStart=/usr/local/bin/gunicorn --workers 3 --bind 127.0.0.1:5000 app:app

[Install]
WantedBy=multi-user.target
```

启动服务：
```
systemctl start film-schedule
systemctl enable film-schedule
```

### 8. 配置HTTPS（可选但推荐）

使用Let's Encrypt获取免费SSL证书：
```
apt install -y certbot python3-certbot-nginx
certbot --nginx -d 您的域名
```

## 维护和更新

- 查看日志：`journalctl -u film-schedule`
- 重启服务：`systemctl restart film-schedule`
- 更新代码：上传新文件后重启服务 