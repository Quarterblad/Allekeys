; Mode-dependent hotkeys for Allegro PCB Editor.
; Read hotkeys.ini beside this script. Allegro loads user_settings.ini from env.

unless(boundp('qbModeKeysTimer) qbModeKeysTimer = nil)
unless(boundp('qbModeKeysMode) qbModeKeysMode = 'uninitialized)
unless(boundp('qbModeKeysProfiles) qbModeKeysProfiles = nil)
unless(boundp('qbModeKeysGlobals) qbModeKeysGlobals = nil)
unless(boundp('qbModeKeysOverrides) qbModeKeysOverrides = nil)

procedure(qbModeKeysReadLines(path)
  let((port trim continuation bom line lineNumber startLine pending rows)
    trim = pcreCompile("^[ \\t]+|[ \\t\\r\\n]+$")
    continuation = pcreCompile("[ \\t]*\\\\$")
    bom = pcreCompile("^\\xEF\\xBB\\xBF")
    port = infile(path)
    unless(port error("Allekeys: cannot read %s\n" path))
    lineNumber = 0
    unwindProtect(
      while(gets(line port)
        lineNumber = lineNumber + 1
        when(lineNumber == 1 line = pcreReplace(bom line "" 1))
        line = pcreReplace(trim line "" 0)
        if(equal(line "") || equal(substring(line 1 1) "#") then
          when(pending
            error("Allekeys: expected a continuation at %s:%d\n" path lineNumber))
        else
          if(pending then
            line = strcat(pending " " line)
          else
            startLine = lineNumber)
          if(pcreExecute(continuation line) then
            pending = pcreReplace(continuation line "" 1)
          else
            rows = cons(list(startLine line) rows)
            pending = nil)))
      close(port))
    when(pending error("Allekeys: unfinished continuation at %s:%d\n" path startLine))
    reverse(rows)))

procedure(qbModeKeysReadIni(path)
  let((header directive row line lineNumber name current sections)
    header = pcreCompile("^\\[([a-z][a-z0-9_]*)\\]$")
    directive = pcreCompile("^(funckey|alias)[ \\t]+([^ \\t]+)[ \\t]+\"(.*)\"$")
    foreach(row qbModeKeysReadLines(path)
      lineNumber = car(row)
      line = cadr(row)
      if(pcreExecute(header line) then
        name = pcreSubstitute(header "\\1")
        when(assoc(name sections)
          error("Allekeys: duplicate [%s] at %s:%d\n" name path lineNumber))
        current = list(name)
        sections = cons(current sections)
      else
        unless(pcreExecute(directive line) && current
          error("Allekeys: expected a section or quoted binding at %s:%d\n" path lineNumber))
        name = pcreSubstitute(directive "\\2")
        when(assoc(name cdr(current))
          error("Allekeys: duplicate binding %s in [%s] at %s:%d\n"
            name car(current) path lineNumber))
        rplacd(current cons(list(name pcreSubstitute(directive "\\1")
                                      pcreSubstitute(directive "\\3")) cdr(current)))))
    foreach(section sections
      rplacd(section reverse(cdr(section))))
    reverse(sections)))

procedure(qbModeKeysReadBinding(name)
  let((value)
    value = axlGetFunckey(name)
    if(value then
      list(name "funckey" value)
    else
      list(name "alias" axlGetAlias(name)))))

procedure(qbModeKeysWriteBinding(binding)
  let((name kind value result)
    name = car(binding)
    kind = cadr(binding)
    value = caddr(binding)
    result = if(equal(kind "funckey") then
      axlSetFunckey(name value)
    else
      axlSetAlias(name value))
    unless(result warn("Allekeys: could not set %s %s\n" kind name))
    result))

procedure(qbModeKeysApply(bindings applied)
  let((name original)
    foreach(binding bindings
      name = car(binding)
      original = qbModeKeysReadBinding(name)
      unless(equal(binding original) || assoc(name applied)
        when(qbModeKeysWriteBinding(binding)
          applied = cons(list(name binding original) applied))))
    applied))

procedure(qbModeKeysRestore(applied)
  let((installed remaining)
    foreach(entry applied
      installed = cadr(entry)
      ; Keep assignments made by another script or by the user in the meantime.
      when(equal(installed qbModeKeysReadBinding(car(entry)))
        unless(qbModeKeysWriteBinding(caddr(entry))
          remaining = cons(entry remaining))))
    remaining))

procedure(qbModeKeysSync()
  let((mode)
    mode = axlUIAppMode('mode)
    unless(equal(mode qbModeKeysMode)
      qbModeKeysOverrides = qbModeKeysRestore(qbModeKeysOverrides)
      qbModeKeysOverrides = qbModeKeysApply(cdr(assoc(mode qbModeKeysProfiles)) qbModeKeysOverrides)
      qbModeKeysMode = mode)
    t))

procedure(qbModeKeysTick(window timerId elapsed)
  when(eq(timerId qbModeKeysTimer)
    qbModeKeysSync()))

procedure(qbModeKeysStart(path)
  let((sections switches common profiles globals delimiter)
    sections = qbModeKeysReadIni(path)
    switches = cdr(assoc("mode_keys" sections))
    common = cdr(assoc("common" sections))
    profiles = setof(section sections !member(car(section) '("mode_keys" "common")))
    foreach(section cons(cons("common" common) profiles)
      foreach(binding cdr(section)
        when(assoc(car(binding) switches)
          error("Allekeys: %s is already assigned in [mode_keys] at %s\n" car(binding) path))))
    delimiter = pcreCompile("[; \\t]+$")
    globals = append(common
      foreach(mapcar binding switches
        list(car(binding) cadr(binding)
          strcat(pcreReplace(delimiter caddr(binding) "" 1) "; qbmodekeys_sync"))))
    unless(qbModeKeysTimer
      unless(axlCmdRegister("qbmodekeys_sync" 'qbModeKeysSync ?cmdType "general")
        error("Allekeys: could not register the synchronization command\n"))
      qbModeKeysTimer = axlUIWTimerAdd(nil 150 nil 'qbModeKeysTick)
      unless(qbModeKeysTimer error("Allekeys: could not start the mode timer\n")))

    qbModeKeysOverrides = qbModeKeysRestore(qbModeKeysOverrides)
    qbModeKeysGlobals = qbModeKeysRestore(qbModeKeysGlobals)
    qbModeKeysGlobals = qbModeKeysApply(globals qbModeKeysGlobals)
    qbModeKeysProfiles = profiles
    qbModeKeysMode = 'uninitialized
    qbModeKeysSync()))

qbModeKeysStart(strcat(axlGetVariable("localenv") "/Allekeys/hotkeys.ini"))
