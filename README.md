# Mark Feit's Sendmail Configuration

This is a Sendmail and OpenDKIM configuration like the one I use on my
system.

Yes, there are Perl scripts in this that should be rewritten in
something more-modern.

This is not a comprehensive guide to running a mail server, just part
of it.


## Sanitization

A number of items in these files have been sanitized for your
protection and replaced with strings that look like `__XXX__`.  Unless
otherwise noted, you will need to find and replace all instances with
real data.

 * `__DOMAIN[1-4]__` - Names of the domains I use with this
   configuration.  The first one is sort of a primary and the others
   are along for the ride.  (E.g., `example.com` or `example.org`.)

 * `__MX__` - Where to send all outbound mail.  I use an external
  outbound MX.  Sendmail should figure this out if not present; just
  `dnl` it.

 * `__SOME_USER__` - A primary user of the system, mostly where to
   send mail to `root` and other system accounts.  (E.g., `bob`)

 * `__SERVER__` - The hostname of the server within `__DOMAIN1__` that's
   runing sendmail.  (E.g., `my-server`)


 * `__ID_STRING__` - Identifiers from long-defunct version control.
   You can probably remove the variables that use these and references to them.

 * `__OSTYPE__` - Part of a hack to make everything work.  Nothing to
   see here.  Move along.


## Installation

For RHEL-dervied systems (Debuntu will be different):

```
dnf -y install \
    mailx \
    opendkim \
    sendmail \
    sendmail-cf \
    cyrus-sasl-plain \
    firewalld \
    m4 \
    make \
    perl

# Do not want.  Exim doesn't play nicely with our custom config.
dnf -y erase exim
```

For all systems:

```
systemctl enable --now opendkim
systemctl enable --now saslauthd
systemctl enable --now sendmail
systemctl enable --now firewalld

firewall-cmd --permanent --add-service=smtp
firewall-cmd --permanent --add-service=smtps

firewall-cmd --reload
```

For initial install or after configuration changes:

```
make -C /path/to/the/top/of/this/tarball
```

## DKIM

During the first `make`, the `dkim` directory will build keys and DNS
zone entries for all domains (`dkim/*.txt`).  The DNS entries must be
added to each zone for other mail systems to believe your DKIM
signatures.


## Dovecot


```
# IMAP Server

dnf -y install \
    dovecot 
```

Copy `dovecot/local.conf` to `/etc/dovecot/local.conf`

```
# This process uses port 80
systemctl stop httpd
sudo certbot certonly --standalone -d mail.__DOMAIN1__
systemctl start httpd

sed -i \
    -e 's|^\(ssl_cert *= *<\).*$|\1/etc/letsencrypt/live/mail.__DOMAIN1__/fullchain.pem|g' \
    -e 's|^\(ssl_key *= *<\).*$|\1/etc/letsencrypt/live/mail.__DOMAIN1__/privkey.pem|g' \
    /etc/dovecot/conf.d/10-ssl.conf

systemctl enable --now dovecot

firewall-cmd --permanent --add-service=imaps

firewall-cmd --reload
