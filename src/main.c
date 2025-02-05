// Specter prototype entry point (the latency prober).
#include <stdio.h>
#include <string.h>
int main(int argc, char **argv) {
    if (argc > 1 && strcmp(argv[1], "--version") == 0) puts("Specter 0.1.0-proto");
    else puts("Specter: prototype ready");
    return 0;
}
