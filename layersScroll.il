
lastLayerIndex = nil
backupCondLayersList = list()

procedure( clearVisibleStatusOfVisibility()
    axlShell("QtSignal ColorVisibilityPane CVPGlobalVisOff clicked")
    axlShell("QtSignal ColorVisibilityPane CVPViewDropdown CurrentIndexChanged '';QtSignal ColorVisibilityPane CVPViewDropdown activated ''")
)

procedure( updateCondLayerList()
    actualCondLayersList = axlSubclassRoute()
    if( actualCondLayersList!=backupCondLayersList
        then
            backupCondLayersList = actualCondLayersList
    )
)

procedure( setupLastLayerIndex(@key (settingIndex nil))
    if( settingIndex
        then
            lastLayerIndex = settingIndex
        else
            if( not(lastLayerIndex)
                then
                    lastLayerIndex = 0
            )
    )
)

procedure( switchLayerViewByDirection(direction)
    axlShell("QtSignal ColorVisibilityPane CVPGlobalVisOff clicked")
    axlShell("QtSignal ColorVisibilityPane CVPViewDropdown CurrentIndexChanged '';QtSignal ColorVisibilityPane CVPViewDropdown activated ''")
    updateCondLayerList()
    setupLastLayerIndex()
    case( direction
        ("Up"
            lastLayerIndex = lastLayerIndex - 1
            if( lastLayerIndex < 0
                then
                    setupLastLayerIndex(?settingIndex length( backupCondLayersList )-1)
            )
            if( lastLayerIndex == length( backupCondLayersList )-1
                then
                    lastLayerIndexStr = "L"
                else
                    lastLayerIndexStr = lsprintf( "%d" lastLayerIndex+1)
            )
        )
        ("Down"
            lastLayerIndex = lastLayerIndex + 1
            if( lastLayerIndex == length( backupCondLayersList )
                then
                    setupLastLayerIndex(?settingIndex 0)
            )
            if( lastLayerIndex == length( backupCondLayersList )-1
                then
                    lastLayerIndexStr = "L"
                else
                    lastLayerIndexStr = lsprintf( "%d" lastLayerIndex+1)
            )
        )
        ("Top"
            setupLastLayerIndex(?settingIndex 0)
            lastLayerIndexStr = "1"
        )
        ("Bottom"
            lastCondLayerIndex = length( backupCondLayersList )-1
            setupLastLayerIndex(?settingIndex lastCondLayerIndex)
            lastLayerIndexStr = "L"
        )
        )
    layerForVisName = nth(lastLayerIndex backupCondLayersList)

    axlDBControl('activeLayer strcat("ETCH/" layerForVisName))
    artworksList = axlGetParam("artwork")->groupMembers

    if( lastLayerIndexStr == "1"
        then
            artworkPrefix = "^L0?1(?:_|$)"
        else
            artworkPrefix = lsprintf( "^L0?%s(?:_|$)" lastLayerIndexStr)
    )
    if( and(lastLayerIndexStr=="L" not(pcreMatchList( "^LL" artworksList )))
        then
            artworkPrefix = lsprintf( "^L0?%d(?:_|$)" length( backupCondLayersList ))
    )
    ; println(artworkPrefix)
    ; println(pcreMatchList( artworkPrefix artworksList ))
    if( pcreMatchList( artworkPrefix artworksList )
        then
            layerFilm = car(pcreMatchList( artworkPrefix artworksList ))
            axlShell(lsprintf("QtSignal ColorVisibilityPane CVPViewDropdown CurrentIndexChanged 'Film: %s';QtSignal ColorVisibilityPane CVPViewDropdown activated 'Film: %s'" layerFilm layerFilm))
        else
            axlShell("QtSignal CVPLayerGrid CVPConductorsShape clicked true;QtSignal CVPLayerGrid CVPPlanesShape clicked true")
            if( or(lastLayerIndex==0 lastLayerIndex==length(backupCondLayersList)-1)
                then
                    if( lastLayerIndex==0
                        then
                            axlVisibleLayer( "DRC ERROR CLASS/PACKAGE_TOP" t )
                            axlVisibleLayer( "DRC ERROR CLASS/PASTEMASK_TOP" t )
                            axlVisibleLayer( "DRC ERROR CLASS/SOLDERMASK_TOP" t )
                            axlVisibleLayer( "PACKAGE GEOMETRY/ASSEMBLY_TOP" t )
                            axlVisibleLayer( "PACKAGE GEOMETRY/PLACE_BOUND_TOP" t )
                            axlVisibleLayer( "PACKAGE GEOMETRY/SILKSCREEN_TOP" t )
                            axlVisibleLayer( "BOARD GEOMETRY/SOLDERMASK_TOP" t )
                            axlVisibleLayer( "BOARD GEOMETRY/SILKSCREEN_TOP" t )
                            axlVisibleLayer( "REF DES/SILKSCREEN_TOP" t )
                    )
                    if( lastLayerIndex==length(backupCondLayersList)-1
                        then
                            axlVisibleLayer( "DRC ERROR CLASS/PACKAGE_BOTTOM" t )
                            axlVisibleLayer( "DRC ERROR CLASS/PASTEMASK_BOTTOM" t )
                            axlVisibleLayer( "DRC ERROR CLASS/SOLDERMASK_BOTTOM" t )
                            axlVisibleLayer( "PACKAGE GEOMETRY/ASSEMBLY_BOTTOM" t )
                            axlVisibleLayer( "PACKAGE GEOMETRY/PLACE_BOUND_BOTTOM" t )
                            axlVisibleLayer( "PACKAGE GEOMETRY/SILKSCREEN_BOTTOM" t )
                            axlVisibleLayer( "BOARD GEOMETRY/SOLDERMASK_BOTTOM" t )
                            axlVisibleLayer( "BOARD GEOMETRY/SILKSCREEN_BOTTOM" t )
                            axlVisibleLayer( "REF DES/SILKSCREEN_BOTTOM" t )
                    )
                else
                    axlVisibleLayer( "DRC ERROR CLASS/INTER_LAYER" t )
                    axlVisibleLayer( "ROUTE KEEPOUT/INNER_PLANE_LAYERS" t )
                    axlVisibleLayer( "ROUTE KEEPOUT/INNER_SIGNAL_LAYERS" t )
            )
            axlVisibleLayer( "BOARD GEOMETRY/CUTOUT" t )
            axlVisibleLayer( "BOARD GEOMETRY/DESIGN_OUTLINE" t )
            axlVisibleLayer( "DRC ERROR CLASS/ALL" t )
            axlVisibleLayer( strcat("DRC ERROR CLASS/" layerForVisName) t )
            axlVisibleLayer( "ROUTE KEEPOUT/ALL" t )
            axlVisibleLayer( strcat("ROUTE KEEPOUT/" layerForVisName) t )
            axlVisibleLayer( "ROUTE KEEPIN/ALL" t )
            axlVisibleLayer( strcat("ETCH/" layerForVisName) t )
            axlVisibleLayer( strcat("PIN/" layerForVisName) t )
            axlVisibleLayer( strcat("VIA CLASS/" layerForVisName) t )
    )
)

procedure( switchLayerTop()
    switchLayerViewByDirection("Top")
)

procedure( switchLayerUp()
    switchLayerViewByDirection("Up")
)

procedure( switchLayerDown()
    switchLayerViewByDirection("Down")
)

procedure( switchLayerBottom()
    switchLayerViewByDirection("Bottom")
)

axlCmdRegister( "switchLayerTop" 'switchLayerTop  )
axlShell("button Swheel_up 'switchLayerTop'")

axlCmdRegister( "switchLayerBottom" 'switchLayerBottom  )
axlShell("button Swheel_down 'switchLayerBottom'")

axlCmdRegister( "switchLayerUp" 'switchLayerUp  )
axlShell("button Cwheel_up 'switchLayerUp'")

axlCmdRegister( "switchLayerDown" 'switchLayerDown  )
axlShell("button Cwheel_down 'switchLayerDown'")
;load("C:/Work/MyArchive/LIB/cis1/Cadence/PCB/Skill/layersScroll.il")
