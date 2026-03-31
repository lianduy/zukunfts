#include <fcntl.h>
#include <jni.h>
#include <poll.h>
#include <pty.h>
#include <stdlib.h>
#include <string.h>
#include <sys/ioctl.h>
#include <sys/types.h>
#include <sys/wait.h>
#include <termios.h>
#include <unistd.h>

// Create a pseudo-terminal and fork a child process
// Returns an int array: [masterFd, pid]
JNIEXPORT jintArray JNICALL
Java_com_zukunft_zukunft_pty_PtyProcess_nativeCreatePty(JNIEnv *env,
                                                        jclass clazz,
                                                        jstring jCommand,
                                                        jint rows, jint columns,
                                                        jobjectArray jEnvVars) {

  const char *command = (*env)->GetStringUTFChars(env, jCommand, NULL);

  // Set up window size
  struct winsize ws;
  ws.ws_row = rows;
  ws.ws_col = columns;
  ws.ws_xpixel = 0;
  ws.ws_ypixel = 0;

  int masterFd;
  pid_t pid = forkpty(&masterFd, NULL, NULL, &ws);

  if (pid < 0) {
    (*env)->ReleaseStringUTFChars(env, jCommand, command);
    jclass exception = (*env)->FindClass(env, "java/io/IOException");
    (*env)->ThrowNew(env, exception, "forkpty() failed");
    return NULL;
  }

  if (pid == 0) {
    // Child process

    // Set environment variables
    int envCount = (*env)->GetArrayLength(env, jEnvVars);
    for (int i = 0; i < envCount; i++) {
      jstring jEnvVar =
          (jstring)(*env)->GetObjectArrayElement(env, jEnvVars, i);
      const char *envVar = (*env)->GetStringUTFChars(env, jEnvVar, NULL);
      putenv(strdup(envVar));
      (*env)->ReleaseStringUTFChars(env, jEnvVar, envVar);
    }

    // Change to app's sandbox directory
    // Use app's private files directory as working directory
    chdir("/data/data/com.zukunft.zukunft/files");

    // Set HOME to app's sandbox directory
    setenv("HOME", "/data/data/com.zukunft.zukunft/files", 1);

    // Execute the shell
    execl(command, command, (char *)NULL);

    // If exec fails, exit
    _exit(127);
  }

  // Parent process
  (*env)->ReleaseStringUTFChars(env, jCommand, command);

  // Set non-blocking mode on master fd
  int flags = fcntl(masterFd, F_GETFL, 0);
  // We keep it blocking for read simplicity

  // Return [masterFd, pid]
  jintArray result = (*env)->NewIntArray(env, 2);
  jint values[2] = {masterFd, pid};
  (*env)->SetIntArrayRegion(env, result, 0, 2, values);

  return result;
}

// Write data to the PTY master
JNIEXPORT void JNICALL Java_com_zukunft_zukunft_pty_PtyProcess_nativeWritePty(
    JNIEnv *env, jclass clazz, jint fd, jbyteArray jData, jint length) {

  jbyte *data = (*env)->GetByteArrayElements(env, jData, NULL);
  write(fd, data, length);
  (*env)->ReleaseByteArrayElements(env, jData, data, JNI_ABORT);
}

// Resize the PTY terminal window
JNIEXPORT void JNICALL Java_com_zukunft_zukunft_pty_PtyProcess_nativeResizePty(
    JNIEnv *env, jclass clazz, jint fd, jint rows, jint columns) {

  struct winsize ws;
  ws.ws_row = rows;
  ws.ws_col = columns;
  ws.ws_xpixel = 0;
  ws.ws_ypixel = 0;
  ioctl(fd, TIOCSWINSZ, &ws);
}

// Close the PTY master file descriptor
JNIEXPORT void JNICALL Java_com_zukunft_zukunft_pty_PtyProcess_nativeClosePty(
    JNIEnv *env, jclass clazz, jint fd) {

  close(fd);
}

// Read data from the PTY master (non-blocking)
JNIEXPORT jbyteArray JNICALL
Java_com_zukunft_zukunft_pty_PtyProcess_nativeReadPty(JNIEnv *env, jclass clazz,
                                                      jint fd) {

  // Set non-blocking mode
  int flags = fcntl(fd, F_GETFL, 0);
  fcntl(fd, F_SETFL, flags | O_NONBLOCK);

  char buffer[4096];
  ssize_t bytesRead = read(fd, buffer, sizeof(buffer) - 1);

  // Restore blocking mode
  fcntl(fd, F_SETFL, flags);

  if (bytesRead > 0) {
    jbyteArray result = (*env)->NewByteArray(env, bytesRead);
    (*env)->SetByteArrayRegion(env, result, 0, bytesRead, (jbyte *)buffer);
    return result;
  }

  return NULL;
}

// Read with timeout using poll
JNIEXPORT jbyteArray JNICALL
Java_com_zukunft_zukunft_pty_PtyProcess_nativeReadPtyWithTimeout(
    JNIEnv *env, jclass clazz, jint fd, jint timeoutMs) {

  struct pollfd pfd;
  pfd.fd = fd;
  pfd.events = POLLIN;
  pfd.revents = 0;

  int ret = poll(&pfd, 1, timeoutMs);
  if (ret <= 0) {
    return NULL; // Timeout or error
  }

  if (!(pfd.revents & POLLIN)) {
    return NULL;
  }

  char buffer[4096];
  ssize_t bytesRead = read(fd, buffer, sizeof(buffer) - 1);

  if (bytesRead > 0) {
    jbyteArray result = (*env)->NewByteArray(env, bytesRead);
    (*env)->SetByteArrayRegion(env, result, 0, bytesRead, (jbyte *)buffer);
    return result;
  }

  return NULL;
}

// Wait for the child process to exit (blocking)
JNIEXPORT jint JNICALL Java_com_zukunft_zukunft_pty_PtyProcess_nativeWaitFor(
    JNIEnv *env, jclass clazz, jint pid) {

  int status;
  waitpid(pid, &status, 0);
  if (WIFEXITED(status)) {
    return WEXITSTATUS(status);
  }
  return -1;
}

// Non-blocking check if process has exited
JNIEXPORT jint JNICALL Java_com_zukunft_zukunft_pty_PtyProcess_nativePollFor(
    JNIEnv *env, jclass clazz, jint pid) {

  int status;
  pid_t result = waitpid(pid, &status, WNOHANG);
  if (result == 0) {
    return -1; // Process still running
  }
  if (result > 0 && WIFEXITED(status)) {
    return WEXITSTATUS(status);
  }
  return -1; // Process exited abnormally
}
