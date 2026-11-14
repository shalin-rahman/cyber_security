CC = gcc
CFLAGS = -Wall

all: vulp vulp_sleep vulp_fixed attack_basic attack_atomic

vulp: vulp.c
	$(CC) $(CFLAGS) -o vulp vulp.c
	sudo chown root vulp
	sudo chmod 4755 vulp

vulp_sleep: vulp_sleep.c
	$(CC) $(CFLAGS) -o vulp_sleep vulp_sleep.c
	sudo chown root vulp_sleep
	sudo chmod 4755 vulp_sleep

vulp_fixed: vulp_fixed.c
	$(CC) $(CFLAGS) -o vulp_fixed vulp_fixed.c
	sudo chown root vulp_fixed
	sudo chmod 4755 vulp_fixed

attack_basic: attack_basic.c
	$(CC) $(CFLAGS) -o attack_basic attack_basic.c

attack_atomic: attack_atomic.c
	$(CC) $(CFLAGS) -o attack_atomic attack_atomic.c

clean:
	rm -f vulp vulp_sleep vulp_fixed attack_basic attack_atomic /tmp/XYZ /tmp/ABC
