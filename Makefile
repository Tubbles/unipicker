PREFIX = $(DESTDIR)/usr/local
UNICODE_VERSION = 15.1.0

.PHONY: all
all: symbols

Blocks.txt:
	wget -O$@ "http://ftp.unicode.org/Public/$(UNICODE_VERSION)/ucd/Blocks.txt"

BlocksReduced.txt: Blocks.txt Blocks.patch
	cp Blocks.txt $@
	patch --merge $@ -p1 < Blocks.patch
	rm -f *.orig

symbols: BlocksReduced.txt
	./generate-symbols.py $< > "$@"

.PHONY: install
install: symbols
	install -d -m755 $(PREFIX)/bin
	install -m755 unipicker $(PREFIX)/bin/unipicker
	install -d -m755 $(PREFIX)/share/unipicker
	install -m644 symbols $(PREFIX)/share/unipicker/symbols
	install -d -m755 $(PREFIX)/etc
	install -b -m644 unipickerrc $(PREFIX)/etc/unipickerrc

.PHONY: uninstall
uninstall: remove

.PHONY: remove
remove:
	-rm -i $(PREFIX)/bin/unipicker
	-rm -i $(PREFIX)/share/unipicker/symbols
	-rmdir -i $(PREFIX)/share/unipicker
	-rm -i $(PREFIX)/etc/unipickerrc

.PHONY: clean
clean:
	rm -f Blocks.txt BlocksReduced.txt symbols
