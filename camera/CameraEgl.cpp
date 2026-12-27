// SPDX-License-Identifier: Apache-2.0

#include <EGL/egl.h>
#include <mutex>

// Sony starts multiple GLContextEGL workers concurrently. The old Adreno
// subdriver shares one gralloc device between them. Serialize display setup
// and teardown in libsomc_chokoballcmn, including the initial lookup before
// Android's per-display reference counting starts. Leave rendering parallel.
static std::mutex displayMutex;

extern "C" EGLDisplay ckbGetDisplay(EGLNativeDisplayType display) {
    std::lock_guard lock(displayMutex);
    return eglGetDisplay(display);
}

extern "C" EGLBoolean ckbInitialize(EGLDisplay display, EGLint* major, EGLint* minor) {
    std::lock_guard lock(displayMutex);
    return eglInitialize(display, major, minor);
}

extern "C" EGLBoolean ckbTerminate(EGLDisplay display) {
    std::lock_guard lock(displayMutex);
    return eglTerminate(display);
}
