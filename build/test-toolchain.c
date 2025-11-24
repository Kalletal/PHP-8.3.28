/* Synology Geminilake Toolchain Test Program
 * Task T015
 *
 * This program verifies the cross-compilation toolchain is working correctly.
 * Compile with: ${CC} -o test-toolchain test-toolchain.c
 * Run on Synology NAS to verify binary compatibility.
 */

#include <stdio.h>
#include <stdlib.h>
#include <sys/utsname.h>
#include <unistd.h>

int main(void) {
    struct utsname sys_info;

    printf("====================================\n");
    printf("Synology Geminilake Toolchain Test\n");
    printf("====================================\n\n");

    // System information
    if (uname(&sys_info) == 0) {
        printf("System Information:\n");
        printf("  OS Name:     %s\n", sys_info.sysname);
        printf("  Node Name:   %s\n", sys_info.nodename);
        printf("  Release:     %s\n", sys_info.release);
        printf("  Version:     %s\n", sys_info.version);
        printf("  Machine:     %s\n", sys_info.machine);
        printf("\n");
    } else {
        fprintf(stderr, "ERROR: Failed to get system information\n");
        return 1;
    }

    // Process information
    printf("Process Information:\n");
    printf("  PID:         %d\n", getpid());
    printf("  PPID:        %d\n", getppid());
    printf("  UID:         %d\n", getuid());
    printf("  GID:         %d\n", getgid());
    printf("\n");

    // Compiler information
    printf("Compiler Information:\n");
    #ifdef __GNUC__
        printf("  GCC Version: %d.%d.%d\n", __GNUC__, __GNUC_MINOR__, __GNUC_PATCHLEVEL__);
    #endif
    #ifdef __x86_64__
        printf("  Architecture: x86_64\n");
    #endif
    #ifdef __linux__
        printf("  Platform:    Linux\n");
    #endif
    printf("\n");

    // File operations test
    printf("File Operations Test:\n");
    const char *test_file = "/tmp/toolchain_test.txt";
    FILE *fp = fopen(test_file, "w");
    if (fp != NULL) {
        fprintf(fp, "Toolchain test successful!\n");
        fclose(fp);
        printf("  Write test:  PASSED (%s)\n", test_file);

        // Read back
        fp = fopen(test_file, "r");
        if (fp != NULL) {
            char buffer[256];
            if (fgets(buffer, sizeof(buffer), fp) != NULL) {
                printf("  Read test:   PASSED\n");
            }
            fclose(fp);
            unlink(test_file);  // Clean up
        }
    } else {
        fprintf(stderr, "  Write test:  FAILED\n");
        return 1;
    }
    printf("\n");

    // Memory allocation test
    printf("Memory Allocation Test:\n");
    void *mem = malloc(1024 * 1024);  // 1MB
    if (mem != NULL) {
        printf("  malloc(1MB): PASSED\n");
        free(mem);
    } else {
        fprintf(stderr, "  malloc(1MB): FAILED\n");
        return 1;
    }
    printf("\n");

    printf("====================================\n");
    printf("ALL TESTS PASSED!\n");
    printf("Toolchain is working correctly.\n");
    printf("====================================\n");

    return 0;
}
