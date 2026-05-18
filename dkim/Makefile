#
# Makefile for a DKIM Key Pair
#

DOMAINS := \
	__DOMAIN1__ \
	__DOMAIN2__ \
	__DOMAIN3__ \
	__DOMAIN4__


SELECTOR := default
BITS := 2048

OPENDKIM := /etc/opendkim
KEYS_DIR := $(OPENDKIM)/keys

OPENDKIM_USER := opendkim
OPENDKIM_GROUP := $(OPENDKIM_USER)

default: build


%.txt:
	./generate-pair \
		"$(shell basename $@ | sed -e 's/-.*$$//')" \
		"$(SELECTOR)" "$(BITS)" .
.PRECIOUS: %.txt


%.raw: %.txt
	tr -d '\n' < '$<' \
	| sed \
		-e 's/"\s*"//g' \
		-e 's/^[^"]*"\(.*\)".*$"/\1\n/' \
	> $@
TO_CLEAN += *.raw



RAWS := $(DOMAINS:%=%-$(SELECTOR).raw)
TXTS := $(DOMAINS:%=%-$(SELECTOR).txt)
PRIVATES := $(DOMAINS:%=%-$(SELECTOR).private)


KEYTABLE=KeyTable
KEYTABLE_HEADER=$(KEYTABLE)-header

$(KEYTABLE): $(KEYTABLE_HEADER)
	cat $(KEYTABLE_HEADER) > $@
	./generate-keytable "$(KEYS_DIR)" "$(SELECTOR)" $(DOMAINS) >> $@
TO_CLEAN += $(KEYTABLE) $(KEYTABLES)


SIGNINGTABLE=SigningTable
SIGNINGTABLE_HEADER=$(SIGNINGTABLE)-header

$(SIGNINGTABLE): $(SIGNINGTABLE_HEADER)
	cat $(SIGNINGTABLE_HEADER) > $@
	./generate-signingtable "$(KEYS_DIR)" "$(SELECTOR)" $(DOMAINS) >> $@
TO_CLEAN += $(SIGNINGTABLE)




build: $(RAWS) $(KEYTABLE) $(SIGNINGTABLE)




INSTALLED_KEYS := $(PRIVATES:%=$(KEYS_DIR)/%)
$(KEYS_DIR)/%: %
	install -o $(OPENDKIM_USER) -g $(OPENDKIM_GROUP) -m 400 -D $< $@

INSTALLED_KEYTABLE := $(OPENDKIM)/$(KEYTABLE)
$(INSTALLED_KEYTABLE): $(KEYTABLE)
	install -o $(OPENDKIM_USER) -g $(OPENDKIM_GROUP) -m 400 -D $< $@

INSTALLED_SIGNINGTABLE := $(OPENDKIM)/$(SIGNINGTABLE)
$(INSTALLED_SIGNINGTABLE): $(SIGNINGTABLE)
	install -o $(OPENDKIM_USER) -g $(OPENDKIM_GROUP) -m 400 -D $< $@

CONFIG := opendkim.conf
INSTALLED_CONFIG := /etc/$(CONFIG)
$(INSTALLED_CONFIG): $(CONFIG)
	install -o $(OPENDKIM_USER) -g $(OPENDKIM_GROUP) -m 400 -D $< $@


install: build $(INSTALLED_KEYS) $(INSTALLED_KEYTABLE) $(INSTALLED_SIGNINGTABLE) \
	$(INSTALLED_CONFIG)
	systemctl reload opendkim


clean:
	rm -rf $(TO_CLEAN) *~

distclean: clean
	rm -rf *.txt *.private
