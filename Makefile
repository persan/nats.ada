

all:


.PHONY: nats.c
nats.c:nats.c.bin/usr/local/include/nats.h

nats.c.bin/usr/local/include/nats.h:
	rm -rf nats.c.build nats.c.bin	
	mkdir -p nats.c.build
	cd nats.c.build; cmake ../nats.c 
	cd nats.c.build; make -j 24
	cd nats.c.build; make install DESTDIR=${CURDIR}/nats.c.bin
	
generate:
	rm -rf .gen  src/gen; mkdir .gen src/gen
	
	echo "#include <nats/nats.h>" >.gen/gen.c
#	echo "#include <nats/adapters/libevent.h>">>.gen/gen.c
#	echo "#include <nats/adapters/libuv.h>">>.gen/gen.c
	echo "#include <nats/status.h>">>.gen/gen.c
	echo "#include <nats/version.h>">>.gen/gen.c
	cd .gen; gcc -I ${CURDIR}/nats.c.bin/usr/local/include/  -c gen.c  -C  -fdump-ada-spec -fada-spec-parent=NATS.Low_Level
	cp  .gen/nats-low_level-nats_*.ads src/gen
	sed -f all.sed -i src/gen/*.ads
	sed -i "s-${CURDIR}/nats.c.bin/usr/local/include/--g" src/gen/*.ads
	gprbuild -c -P nats-ada.gpr src/gen/*.ads
