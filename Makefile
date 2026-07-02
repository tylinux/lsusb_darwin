PREFIX ?= /usr/local
BINDIR := $(PREFIX)/bin

BINARY := lsusb
BUILD_DIR := .build/release

.PHONY: all build install uninstall clean

all: build

build:
	swift build -c release

install: build
	install -d $(BINDIR)
	install -m 755 $(BUILD_DIR)/$(BINARY) $(BINDIR)/$(BINARY)

uninstall:
	rm -f $(BINDIR)/$(BINARY)

clean:
	rm -rf .build
