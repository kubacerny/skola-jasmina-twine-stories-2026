# Interaktivní Twine příběhy 2026

Statický web školy Jasmína pro doménu
`twinestories2026.skolajasmina.cz`.

## Místní náhled

Pokud používáte pnpm:

```bash
pnpm dev
```

Server běží pouze na lokálním počítači na adrese
<http://127.0.0.1:4173/>. Instalace závislostí není potřebná, `package.json`
pouze poskytuje krátký příkaz. Potřebný je Python 3.

Stejný server lze spustit bez pnpm:

```bash
python3 -m http.server 4173 --bind 127.0.0.1
```

Po úpravách HTML stačí obnovit stránku v prohlížeči. Server zastavíte pomocí
`Ctrl+C`.

## Požadavky

- Debian nebo Ubuntu s `apt`
- veřejná IPv4/IPv6 adresa serveru
- DNS záznamy `A`/`AAAA` pro
  `twinestories2026.skolajasmina.cz` a
  `www.twinestories2026.skolajasmina.cz`
- otevřené porty 80 a 443
- e-mail pro registraci certifikátu Let's Encrypt

## První nasazení

Repozitář musí být checkoutnutý přesně v tomto adresáři:

```text
/srv/www/skola-jasmina-twine-stories-2026
```

Jako root spusťte:

```bash
cd /srv/www/skola-jasmina-twine-stories-2026
chmod +x deploy.sh
CERTBOT_EMAIL="vas-email@example.cz" ./deploy.sh
```

Skript nainstaluje Apache 2 a Certbot, aktivuje potřebné moduly, nainstaluje
virtuální host, nastaví oprávnění souborů a získá HTTPS certifikát přes Certbot.
Znovu použít jej lze přímo stejným příkazem.

Před spuštěním Certbotu musí DNS obou názvů směřovat na tento server.

## Nasazení bez získání certifikátu

Pro případ, že je certifikát spravovaný jiným způsobem:

```bash
cd /srv/www/skola-jasmina-twine-stories-2026
SKIP_CERTBOT=1 ./deploy.sh
```

## Aktualizace webu

Při dalších nasazeních aktualizujte checkout a znovu spusťte skript:

```bash
cd /srv/www/skola-jasmina-twine-stories-2026
git pull --ff-only
CERTBOT_EMAIL="vas-email@example.cz" ./deploy.sh
```

Konfigurace Apache je ve
[`apache/twinestories2026.skolajasmina.cz.conf`](apache/twinestories2026.skolajasmina.cz.conf).

## Přesměrování a SEO

- HTTP, `www` a `index.html` se přesměrovávají stavem 308 na kanonické HTTPS.
- Koncové lomítko u souborových URL se odstraňuje stavem 308.
- Kořenová adresa je kanonické URL `/`.
- Všechny HTML stránky obsahují vlastní `description`, canonical URL a Open Graph
  metadata.
- Sitemap a pravidla pro vyhledávače jsou v `sitemap.xml` a `robots.txt`.
- Certbot spravuje certifikát i jeho pravidelnou obnovu přes `certbot.timer`.

## Kontrola

```bash
apache2ctl configtest
systemctl status apache2
systemctl list-timers certbot.timer
curl -I http://twinestories2026.skolajasmina.cz/
curl -I https://twinestories2026.skolajasmina.cz/
```
