
```
apt update
apt install -y nginx
```

# disable listening on IPv6
```
grep -Rni '\[::\]:80' /etc/nginx/

# remove listener
nano /etc/nginx/sites-enabled/default
#Comment out listen [::]:80 default_server;

```

```
systemctl start nginx
systemctl enable nginx
systemctl enable --now nginx

systemctl status nginx

nginx -t

nginx -v
ss -lntp | grep ':80'
curl http://localhost
```

## Configure NGinx
Must remove default , renaming won't work
```
rm /etc/nginx/sites-enabled/default
```
`nano /etc/nginx/sites-available/installfileserver`
add
```

server {
    listen 80;
    server_name localhost;

    root /srv;

    location / {
        autoindex on;
    }
}
```


```
# check nginx syntax
nginx -t
# reload
systemctl reload nginx

```