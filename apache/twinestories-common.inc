DocumentRoot /srv/www/skola-jasmina-twine-stories-2026
DirectoryIndex index.html

RewriteEngine On

# Let Certbot complete HTTP challenges before the certificate exists.
RewriteCond %{REQUEST_URI} !^/\.well-known/acme-challenge/
RewriteCond %{HTTP_HOST} !^twinestories2026\.skolajasmina\.cz$ [NC,OR]
RewriteCond %{HTTPS} !=on
RewriteRule ^ https://twinestories2026.skolajasmina.cz%{REQUEST_URI} [R=308,L,NE]

RewriteRule ^index\.html$ / [R=308,L,NE]
RewriteCond %{REQUEST_FILENAME} !-d
RewriteRule ^(.+)/$ /$1 [R=308,L,NE]

<Directory /srv/www/skola-jasmina-twine-stories-2026>
    Options -Indexes +FollowSymLinks
    AllowOverride None
    Require all granted
</Directory>

<LocationMatch "^/\.git(?:/|$)">
    Require all denied
</LocationMatch>

<FilesMatch "^(?:\.|.*~$)">
    Require all denied
</FilesMatch>

<IfModule mod_headers.c>
    Header always set X-Content-Type-Options "nosniff"
    Header always set X-Frame-Options "SAMEORIGIN"
    Header always set Referrer-Policy "strict-origin-when-cross-origin"
    Header always set Permissions-Policy "camera=(), microphone=(), geolocation=()"
</IfModule>

<IfModule mod_expires.c>
    ExpiresActive On
    ExpiresByType image/jpeg "access plus 1 month"
    ExpiresByType image/png "access plus 1 month"
    ExpiresByType text/css "access plus 1 week"
    ExpiresByType application/javascript "access plus 1 week"
</IfModule>
