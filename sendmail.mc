divert(-1)dnl

dnl # -------------------------------------------------------------------------

dnl NOTE:
dnl
dnl This configuration requires that saslauthd be running.

dnl # -------------------------------------------------------------------------

include(`/usr/share/sendmail-cf/m4/cf.m4')

VERSIONID(`$Revision: 1.24 $')
OSTYPE(linux)dnl

dnl # -------------------------------------------------------------------------

FEATURE(masquerade_envelope)dnl
FEATURE(masquerade_entire_domain)dnl
MASQUERADE_DOMAIN(__DOMAIN1__ __DOMAIN2__ __DOMAIN3__ __DOMAIN4__)dnl

FEATURE(accept_unqualified_senders)
FEATURE(access_db, `hash -T<TMPF> /etc/mail/access.db')
FEATURE(domaintable, `hash /etc/mail/domaintable.db')
FEATURE(mailertable, `hash /etc/mail/mailertable.db')
FEATURE(nouucp,`reject')
FEATURE(relay_entire_domain)
FEATURE(use_ct_file)
FEATURE(use_cw_file)
FEATURE(delay_checks)dnl

dnl # Turn on ratecontrol and don't delay checks:
FEATURE(`ratecontrol', `nodelay',`terminate')dnl
FEATURE(`virtusertable')dnl

dnl # temporary debugging level dnl
dnl define(`confLOG_LEVEL', `22')dnl
dnl define(`confLOG_LEVEL', `98')dnl

dnl Relay through a known-good relay
define(`SMART_HOST', `__MX__')dnl

define(`ALIAS_FILE',`/etc/mail/aliases')
define(`confALIAS_WAIT', `10s')
define(`confCT_FILE', `/etc/mail/trusted-users')
define(`confCW_FILE', `/etc/mail/sendmail.cw')
define(`confPRIVACY_FLAGS', `goaway,noreceipts')
define(`confTO_IDENT', `0s')
define(`confTO_QUEUERETURN', `5d')
define(`confTO_QUEUEWARN', `4h')

dnl # -------------------------------------------------------------------------

dnl #
dnl # Set up listening ports.
dnl #

DAEMON_OPTIONS(`Port=smtp,       Name=MTA,        Family=inet6')dnl
DAEMON_OPTIONS(`Port=smtps,      Name=SSA, M=Eas, Family=inet6')dnl

dnl # This section contains smtp auth directives
dnl #
dnl # The following allows relaying if the user authenticates, and disallows
dnl # plaintext authentication (PLAIN/LOGIN) on non-TLS links.
dnl # The y disallows anonymous logins
define(`confAUTH_OPTIONS', `A p')dnl

dnl # Those mechanisms are also trusted.

TRUST_AUTH_MECH(`LOGIN PLAIN')dnl
define(`confAUTH_MECHANISMS', `LOGIN PLAIN')dnl


dnl # Next, we tell sendmail where to find the certificates:

dnl # Server certs
define(`CERT_DIR', `/etc/letsencrypt/live/mail.__DOMAIN1__')
define(`confCACERT_PATH', `CERT_DIR')
define(`confCACERT', `CERT_DIR/fullchain.pem')
define(`confSERVER_CERT', `CERT_DIR/cert.pem')
define(`confSERVER_KEY', `CERT_DIR/privkey.pem')
define(`confCLIENT_CERT', `CERT_DIR/cert.pem')
define(`confCLIENT_KEY', `CERT_DIR/privkey.pem')

dnl define(`confDONT_BLAME_SENDMAIL',`groupreadablekeyfile')dnl

dnl # Cert revocations
define(`confCRL', `/etc/mail/revoke.crl')


MAILER(local)
MAILER(smtp)


dnl # This has to be after the MAILER lines.
LOCAL_CONFIG


# Sign with OpenDKIM
INPUT_MAIL_FILTER(`opendkim', `S=inet:8891@localhost')


HX-Envelope-To: $u
H?l?X-Envelope-From: $f
