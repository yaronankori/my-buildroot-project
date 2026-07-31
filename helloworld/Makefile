CC ?= gcc
CFLAGS ?= -Wall -O2

all: helloworld

helloworld: helloworld.c
	$(CC) $(CFLAGS) -o helloworld helloworld.c

clean:
	rm -f helloworld

.PHONY: all clean
