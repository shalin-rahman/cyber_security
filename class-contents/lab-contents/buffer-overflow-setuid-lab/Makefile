CC = gcc
FLAGS = -z execstack -fno-stack-protector

L1 = 100
L2 = 160
L3 = 200
L4 = 10

all: stack-L1 stack-L2 stack-L3 stack-L4 stack-L1-dbg stack-L2-dbg stack-L3-dbg stack-L4-dbg a32.out a64.out

# Level 1 (32-bit)
stack-L1: stack.c
	$(CC) -m32 -DBUF_SIZE=$(L1) $(FLAGS) -o stack-L1 stack.c
	sudo chown root stack-L1
	sudo chmod 4755 stack-L1

stack-L1-dbg: stack.c
	$(CC) -m32 -DBUF_SIZE=$(L1) $(FLAGS) -g -o stack-L1-dbg stack.c

# Level 2 (32-bit)
stack-L2: stack.c
	$(CC) -m32 -DBUF_SIZE=$(L2) $(FLAGS) -o stack-L2 stack.c
	sudo chown root stack-L2
	sudo chmod 4755 stack-L2

stack-L2-dbg: stack.c
	$(CC) -m32 -DBUF_SIZE=$(L2) $(FLAGS) -g -o stack-L2-dbg stack.c

# Level 3 (64-bit)
stack-L3: stack.c
	$(CC) -DBUF_SIZE=$(L3) $(FLAGS) -o stack-L3 stack.c
	sudo chown root stack-L3
	sudo chmod 4755 stack-L3

stack-L3-dbg: stack.c
	$(CC) -DBUF_SIZE=$(L3) $(FLAGS) -g -o stack-L3-dbg stack.c

# Level 4 (64-bit small buffer)
stack-L4: stack.c
	$(CC) -DBUF_SIZE=$(L4) $(FLAGS) -o stack-L4 stack.c
	sudo chown root stack-L4
	sudo chmod 4755 stack-L4

stack-L4-dbg: stack.c
	$(CC) -DBUF_SIZE=$(L4) $(FLAGS) -g -o stack-L4-dbg stack.c

# Shellcode runners
a32.out: call_shellcode.c
	$(CC) -m32 -z execstack -o a32.out call_shellcode.c

a64.out: call_shellcode.c
	$(CC) -z execstack -o a64.out call_shellcode.c

clean:
	rm -f stack-L* a32.out a64.out badfile
