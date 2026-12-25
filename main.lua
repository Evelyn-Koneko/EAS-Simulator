--- helper functions
    local json = require("json")

    function string.split (inputstr, sep)
        -- if sep is null, set it as space
        if sep == nil then
            sep = '%s'
        end
        -- define an array
        local t={}
        -- split string based on sep   
        for str in string.gmatch(inputstr, '([^'..sep..']+)') 
        do
            -- insert the substring in table
            table.insert(t, str)
        end
        -- return the array
        return t
    end

    function string.replace(str, pos, r)
        return str:sub(1, pos-1) .. r .. str:sub(pos+1)
    end

    function loadHeader(option)
            local headerRaw = ""
          --  if option == "2" then

                if not io.open("./eas.wav") then
                    error("You need an audio WAV file titled 'eas.wav' with valid SAME headers!")
                end

                local cmd = "ffmpeg -i ./eas.wav -f s16le -acodec pcm_s16le -ar 22050 -ac 1 - | multimon-ng -t raw -a EAS -"
                local multimon = assert(io.popen(cmd, "r"), "You need ffmpeg and multimon-ng for this to work!")

                for v in multimon:lines() do
                    if v:sub(1, 9) == "EAS: ZCZC" then
                        print(v:sub(6, #v))
                        headerRaw = v:sub(6, #v)
                    end
                end
                easFile = true
            --[[
            else  
                print("Input your EAS header here:")
                headerRaw = io.read()
            end
            ]]

            if headerRaw:sub(1, 4) ~= "ZCZC" then
                print("Loading default header!")
                headerRaw = "ZCZC-EAS-CDW-036071+0015-3552202-nil"
                print(headerRaw)
            end
            return headerRaw
    end

    function parseHeader(headerRaw)
            local i = #headerRaw

            while headerRaw:sub(i, i) ~= "+" do
                i = i - 1
            end

            headerRaw = string.replace(headerRaw, i, "-+-")


            return string.split(headerRaw, "-")
    end

    function getCounty(code)
        
        for i, v in pairs(counties) do
           -- print(code)
            if code:sub(1,1) == "0" then
                code = code:sub(2, #code)
            end
            if v[2] .. v[3] == code then print(v[2] .. v[3]) return v[1] end
        end
        for i, v in pairs(states) do
           -- print(code)
            if code:sub(1,1) == "0" then
                code = code:sub(2, #code)
            end
            if v[2] .. v[3] == code then print(v[2] .. v[3]) return v[1] end
        end
        return "Not a county."

    end
        
    function getPurgeTime(time)
        --formatted HHMM
        local hrs = tonumber(time:sub(1, 2))
        local min = tonumber(time:sub(3, 4))

        local issuehrs = tonumber(issue:sub(4, 5))
        local issuemins = tonumber(issue:sub(6, 7))

        issuehrs = issuehrs + hrs
        issuemins = issuemins + min

        while issuemins >= 60 do
            issuemins = issuemins - 60
            issuehrs = issuehrs + 1 
        end
        while issuehrs >= 24 do
            issuehrs = issuehrs - 24
        end

        return tostring(issuehrs) .. ":" .. tostring(issuemins) .. " UTC"

    end

    function messageFormat(org, event, location, purge, callsign)

        Orgs = {
            EAS = "An EAS Participant has";
            WXR = "The National Weather Service has";
            CIV = "Civil Authorities have";
            PEP = "The National Public Warning System has";
        }


        local counties = {}

        local purge = getPurgeTime(purge)

        local org = Orgs[org] or org

        local event = easEventCodes[event] or event

        local callsign = callsign or " "

        for i, v in pairs(location) do
            table.insert(counties, getCounty(v))
        end
        counties = table.concat(counties, ", ")


        local message = org ..
        " issued a " ..
        event ..
        " for the following counties or areas: " ..
        counties .. 
        ". Effective until " .. 
        purge .. 
        ". " ..
        callsign


        return message
    end

    function parseCounties(header)
            local locations = {}
    
            local i = #header
            while header[i] ~= "+" do
                i = i - 1
            end
            table.remove(header, i)
            i = i - 1
            -- i is now the end of the location codes

            local locationCodesPos = i
            table.insert(locations, header[4]) -- starts at 4
            while i ~= 4 do
                table.insert(locations, header[i])
                i=i-1
            end
            return locations, locationCodesPos
    end


--- helper functions

function love.load()
    --print("Type of input (1- text, 2 - audio)")

   -- local option = io.read()

    local headerRaw = loadHeader(option)

    local header = parseHeader(headerRaw)

    local countiesh = io.open("./counties.json", "r")

    local countiesJson = ""

    while true do

        local read = countiesh:read(2048)

        if not read then break end

        countiesJson = countiesJson .. read

    end

    countiesh:close()

    counties = json.decode(countiesJson)

    states = {
        {"Alabama", "1", "000"};
        {"Alaska", "2", "000"};
        {"Arizona", "4", "000"};
        {"Arkansas", "5", "000"};
        {"California", "6", "000"};
        {"Colorado", "8", "000"};
        {"Conneticut", "9", "000"};
        {"Delaware", "10", "000"};
        {"District of Columbia", "11", "000"};
        {"Florida", "12", "000"};
        {"Georgia", "13", "000"};
        {"Hawaii", "15", "000"};
        {"Idaho", "16", "000"};
        {"Illinois", "17", "000"};
        {"Indiana", "18", "000"};
        {"Iowa", "19", "000"};
        {"Kansas", "20", "000"};
        {"Kentucky", "21", "000"};
        {"Louisiana", "22", "000"};
        {"Maine", "23", "000"};
        {"Maryland", "24", "000"};
        {"Massachusetts", "25", "000"};
        {"Michigan", "26", "000"};
        {"Minnesota", "27", "000"};
        {"Missisippi", "28", "000"};
        {"Missouri", "29", "000"};
        {"Montana", "30", "000"};
        {"Nebraska", "31", "000"};
        {"Nevada", "32", "000"};
        {"New Hampshire", "33", "000"};
        {"New Jersey", "34", "000"};
        {"New Mexico", "35", "000"};
        {"New York", "36", "000"};
        {"North Carolina", "37", "000"};
        {"North Dakota", "38", "000"};
        {"Ohio", "39", "000"};
        {"Oklahoma", "40", "000"};
        {"Oregon", "41", "000"};
        {"Pennsylvania", "42", "000"};
        {"Rhode Island", "44", "000"};
        {"South Carolina", "45", "000"};
        {"South Dakota", "46", "000"};
        {"Tennessee", "47", "000"};
        {"Texas", "48", "000"};
        {"Utah", "49", "000"};
        {"Vermont", "50", "000"};
        {"Virginia", "51", "000"};
        {"Washington", "53", "000"};
        {"West Virginia", "54", "000"};
        {"Wisconsin", "55", "000"};
        {"Wyoming", "56", "000"};

    }

    easFormat = {

        "MARKER";
        "ORGANIZATION";
        "EVENT CODE";
        "LOCATION CODES";
        "PURGE TIME";
        "ISSUE TIME";
        "CALLSIGN";

    }

    easOrgs = {
        EAS = "Broadcast Station\nor Cable System";
        WXR = "National Weather Service";
        CIV = "Civil Authorities";
        PEP = "National Public Warning System";
    }

    easEventCodes = { -- alphabetical order. this DOES have unimplemented alerts because i wanted to
        
        ADR = "Administrative Message";
        AVA = "Avalanche Watch";
        AVW = "Avalanche Warning";
        BHW = "Biological Hazard Warning";
        BLU = "Blue Alert";
        BWW = "Boil Water Warning";
        BZW = "Blizzard Warning";
        CAE = "Child Abduction Emergency";
        CDW = "Civil Danger Warning";
        CEM = "Civil Emergency Message";
        CFA = "Costal Flood Watch";
        CFW = "Costal Flood Warning";
        CHW = "Chemical Hazard Warning";
        DBA = "Dam Watch";
        DBW = "Dam Break Warning";
        DEW = "Contagious Disease Warning";
        DMO = "Practice or Demo Warning";
        DSW = "Dust Storm Warning";
        EAN = "National Emegency Message";
        EAT = "Emergency Action Termination";
        EQW = "Earthquake Warning";
        EVA = "Evacuation Watch";
        EVI = "Evacuation Immediate";
        EWW = "Extreme Wind Warning";
        FFA = "Flash Flood Watch";
        FFW = "Flash Flood Warning";
        FFS = "Flash Flood Statement"; -- heh ffs for fucks sake nyehehehehhehe im so evil
        FLA = "Flood Watch";
        FLW = "Flood Warning";
        FLS = "Flood Statement";
        FRW = "Fire Warning";
        FCA = "Freeze Watch";
        FCW = "Food Contamination Warning";
        FZW = "Freeze Warning";
        HLS = "Hurricane Local Statement";
        HMW = "Hazardous Materials Warning";
        HUA = "Hurricane Watch";
        HUW = "Hurricane Warning";
        HWA = "High Wind Watch";
        HWW = "High Wind Warning";
        IBW = "Iceberg Warning";
        IFW = "Industrial Fire Warning";
        LAE = "Local Area Emergency";
        LEW = "Law Enforcement Warning";
        LSW = "Landslide Warning";
        MEP = "Missing and Endangered Persons";
        NPT = "Nationwide Test of the Emergency Alert System";
        NST = "National Silent Test"; --wtf?? why would this be on tv
        NUW = "Nuclear Power Plant Warning";
        POS = "Power Outage Statement";
        RHW = "Radiological Hazard Warning";
        RMT = "Required Monthly Test";
        RWT = "Required Weekly Test";
        SMW = "Special Marine Warning";
        SMA = "Special Marine Watch";
        SPS = "Special Weather Statement"; -- wow a bunch of specials here huh
        SPW = "Shelter In-Place Warning";
        SQW = "Snow Squall Warning";
        SSA = "Storm Surge Watch";
        SSW = "Storm Surge Warning";
        SVA = "Severe Thunderstorm Watch";
        SVR = "Severe Thunderstorm Warning";
        SVS = "Severe Weather Statement";
        TOA = "Tornado Watch";
        TOR = "Tornado Warning";
        TOE = "911 Telephone Outage Emergency";
        TRA = "Tropical Storm Watch";
        TRW = "Tropical Storm Warning";
        TSA = "Tsunami Watch";
        TSW = "Tsunami Warning";
        VOW = "Volcano Warning";
        WSA = "Winter Storm Watch";
        WSW = "Winter Storm Warning";
        WFA = "Wildfire Watch";
        WFW = "Wildfire Warning";


    }



    width, height = love.graphics.getDimensions()

    org = easOrgs[header[2]] or string.rep("\t", 9) .. header[2]

    event = easEventCodes[header[3]] or  header[3]


    messageOrg = header[2]

    messageEvent = header[3]

    locations, locationCodesPos = parseCounties(header)

    purge = header[locationCodesPos + 1] 

    issue = header[locationCodesPos + 2]

    callsign = header[locationCodesPos + 3]



    message = messageFormat(messageOrg, messageEvent, locations, purge, callsign)

    messageX = width + (25*2)

    print(message)



    printText = "EMERGENCY ALERT SYSTEM\n\n\n\n" .. 
    --message .. 
    org .. 
    "\n\n" .. 
    "Issued a\n\n" .. 
    event

    if easFile then
        love.audio.newSource("eas.wav", "stream"):play()
    end
end

function love.update(dt)
    messageX = messageX - 150 * dt
    if messageX <= -(width + (#message * 25)) then
        messageX = width + (25*2)
    end
end

function love.draw()


    local font = love.graphics.newFont("FONT.ttf")

    love.graphics.print(message, font, messageX, height/4.5, 0, 3)

    love.graphics.printf(printText, font,  0, height / 7, width/3, "center", 0, 3)


end