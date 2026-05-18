#
# Mail Hub Configuration Makefile
#

default: cycle

ETC=/etc
ETCMAIL=$(ETC)/mail
ETCLISTS=$(ETCMAIL)/lists

OWNER_U=root
OWNER_G=root

# These files get hashed before installation
DBS= \
	access \
	domaintable \
	genericstable \
	mailertable \
	userdb \
	virtusertable


# Normal, everyday files
PLAINFILES= \
	helpfile \
	local-host-names \
	mailertable \
	sendmail.cf \
	sendmail.cw \
	sendmail.mc \
	submit.cf \
	submit.mc \
	trusted-users \
	virtusertable \
	aliases \
	aliases.db \
	$(DBS) \
	revoke.crl


# Always try to rebuild this, but only once daily.
# TODO: There should be a cron job that updates this.
revoke.crl::
	find . -name revoke.crl -mtime +1 | xargs -r rm -f
	[ -e revoke.crl ] || curl -o "$@" "http://www.cacert.org/revoke.crl"
TO_CLEAN += revoke.crl

# All of the above
FILES=$(PLAINFILES) $(DBS:%=%.db)

# These get linked to from $(ETC) to $(ETCMAIL)
LINKS=\
	aliases \
	sendmail.cf

TOINSTALL=\
	$(FILES:%=$(ETCMAIL)/%) \


build: $(FILES)


# Anything in $(ETCMAIL) is a real file
$(ETCMAIL)/%: %
	rm -f $@
	cp $< $@
	chown $(OWNER_U).$(OWNER_G) $@
	chmod 444 $@

# Certs are a special case
$(ETCMAIL)/cert.pem: cert.pem
	rm -f $@
	install -m 400 $< $@
	chmod 400 $@


# Anything in $(ETC) is a symlink
$(ETC)/%: $(ETCMAIL)/%
	rm -f $@
	ln -s $< $@

%.cf: %.mc
	m4 -Q $< > $@
	chmod 444 $@
TO_CLEAN += *.cf

%.db: sendmail.cf
TO_CLEAN += $(DBS:%=%.db)

# One special case:
$(ETCMAIL)/aliases.db: $(ETCMAIL)/aliases
	chown root $(ETCMAIL)
	rm -f $@
	touch $@
	newaliases



# Everything else
%.db: % sendmail.cf
	rm -f $@
	touch $@
	makemap.sendmail -s -d -C sendmail.cf hash $@ < $< 2>&1

aliases: aliases-unsifted
	./sift-aliases $< > $@
TO_CLEAN += aliases

aliases-unsifted::
	cp -f aliases-manual $@
	./build-name-aliases >> $@
	./build-pseudo-aliases >> $@
	./build-group-aliases >> $@
TO_CLEAN += aliases-unsifted

userdb:
	rm -f $@
	./build-userdb > $@
TO_CLEAN += userdb

genericstable::
	rm -f $@
	./build-genericstable > $@
TO_CLEAN += genericstable

start stop:
	systemctl "$@" sendmail

status:
	systemctl "$@" sendmail | cat

install: $(FILES:%=$(ETCMAIL)/%) $(LINKS:%=$(ETC)/%)
	make -C dkim install
	chown -R $(OWNER_U).$(OWNER_G) $(ETCMAIL)
	chmod 755 $(ETCMAIL)
	chmod o+r $(ETCMAIL)/aliases.db

cycle: stop install start status

uninstall:
	rm -f $(TOINSTALL) $(LINKS:%=$(ETC)/%)

clean:
	make -C dkim clean
	rm -rf $(TO_CLEAN) *~
