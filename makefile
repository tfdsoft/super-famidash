
CA65ARGS = --cpu 65816 --smart

.DEFAULT_GOAL = main

main:	
	mkdir -p TMP
	ca65 src/main.s $(CA65ARGS) -o TMP/the_game.o -g
	ca65 src/sniperengine/sniperengine.s $(CA65ARGS) -o TMP/sniperengine.o -g

	mkdir -p OUT
	mkdir -p OUT/main
	ld65 TMP/*.o -C exhirom.cfg -o OUT/main/test.sfc --dbgfile OUT/main/test.dbg

clean:
