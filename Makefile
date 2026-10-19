CXX ?= g++
VERSION := 0.1.1
CXXFLAGS ?= -O2 -std=c++17 -Wall -Wextra
TESTFLAGS ?= -O1 -g -std=c++17 -Wall -Wextra -fsanitize=address,undefined -fno-omit-frame-pointer
# The binary reports this version for --version. version.hpp carries the same
# value as a fallback for builds that do not go through this Makefile.
CPPFLAGS += -DSPECTER_VERSION='"$(VERSION)"'

all: specter

specter: main.cpp probe.hpp stats.hpp version.hpp
	$(CXX) $(CPPFLAGS) $(CXXFLAGS) -o $@ main.cpp

# Deterministic verification harness: no sockets, no DNS, no wall-clock input.
verify: tests/verify.cpp probe.hpp stats.hpp specter
	$(CXX) $(CPPFLAGS) $(CXXFLAGS) -o tests/verify tests/verify.cpp

test: verify
	./tests/verify ./specter

# Same checks under AddressSanitizer + UBSan to catch memory/UB defects in the
# parsing and statistics code paths.
test-sanitize: tests/verify.cpp probe.hpp stats.hpp version.hpp
	$(CXX) $(CPPFLAGS) $(TESTFLAGS) -o tests/verify-sanitize tests/verify.cpp
	$(CXX) $(CPPFLAGS) $(TESTFLAGS) -o specter-sanitize main.cpp
	./tests/verify-sanitize ./specter-sanitize

clean:
	rm -f specter specter-sanitize tests/verify tests/verify-sanitize

.PHONY: all clean verify test test-sanitize
