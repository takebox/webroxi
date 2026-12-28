include_guard()

# Audio backend -- how we output audio to the speakers.
if (APPLE AND NOT IOS)
    set(WEBROXI_AUDIO_BACKEND "AUDIO_UNIT")
    return()
elseif (NOT WIN32)
    pkg_check_modules(PULSEAUDIO IMPORTED_TARGET libpulse)

    if (PULSEAUDIO_FOUND)
        set(WEBROXI_AUDIO_BACKEND "PULSE")
        return()
    endif()
else()
    set(WEBROXI_AUDIO_BACKEND "WASAPI")
    return()
endif()

message(WARNING "No audio backend available")
