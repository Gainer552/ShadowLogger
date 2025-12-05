ShadowLogger - Realtime Behavioral Threat Detection

ShadowLogger is a zero-dependency, real-time behavioral detection engine for Linux systems.
It monitors for stealthy, fileless, and historically invisible attacks that evade traditional
logging, EDR, and SIEM systems.

ShadowLogger provides advanced detection capabilities such as:
- Fileless Execution Detection (memfd + deleted executables).
- Bash History Evasion Monitoring.
- Subshell / Forkbomb Behavioral Detection.
- Real-time terminal dashboard output with color-coded sections.
- Continuous log output to a timestamped file.

This tool is designed for blue teams, IR personnel, SOC analysts, and power users who need
visibility into otherwise invisible system behaviors.

Features

1. Fileless Execution Detection
   - Scans /proc for processes backed by memfd: anonymous memory or deleted executables.
   - Detects early-stage malware, in-memory loaders, and unpacked payloads.

2. Bash History Evasion Detection
   - Identifies shell sessions where HISTFILE is missing or unset.
   - Flags activity that will not appear in .bash_history.
   - Captures PID, user, and timestamp.

3. Subshell / Fork Bomb Detection
   - Monitors for processes spawning excessive children (>10).
   - Detects bot loops, worms, runaway scripts, and malicious stagers.

4. Real-Time Terminal Dashboard
   - Auto-refreshing interface similar to htop.
   - Color-coded severity indicators.
   - Tabular data for rapid analyst consumption.

5. Logfile Generation
   - All detections are permanently logged to a timestamped .txt file.
   - Useful for audits, incident response, or forensic review.

Usage

Run ShadowLogger directly:

    chmod +x shadowlogger.sh
    ./shadowlogger.sh

A logfile will automatically be created in the current working directory with a format such as:

    ShadowLog_YYYYMMDD_HHMMSS.txt

Advanced Notes

ShadowLogger monitors ephemeral, stealthy, and high-frequency behaviors that are normally
invisible to traditional Linux tooling. It is engineered to operate with zero dependencies,
making it suitable for hardened, minimal, or offline systems.

Legal Disclaimer

ShadowLogger is provided for defensive and lawful security monitoring only. You are solely
responsible for ensuring compliance with applicable laws, regulations, and policies. The
authors and distributors of this software assume no liability for misuse, damage, legal
consequences, or security outcomes resulting from its use. Use at your own risk.
