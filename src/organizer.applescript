use framework "AppKit"
use framework "Foundation"
use scripting additions

on run argv
    set restoreMode to false
    set testMode to false
    if (count of argv) > 0 then
        set restoreMode to (item 1 of argv is "--restore")
        set testMode to (item 1 of argv is "--test")
    end if
    set supportPath to (POSIX path of (path to home folder)) & "Library/Application Support/桌面整理/"
    set backupPath to supportPath & "上次图标位置.plist"
    set statusPath to supportPath & "最近运行.txt"
    try
        set fm to current application's NSFileManager's defaultManager()
        fm's createDirectoryAtPath:supportPath withIntermediateDirectories:true attributes:(missing value) |error|:(missing value)
        tell application "Finder"
            set desktopItems to every item of desktop
        end tell
        if restoreMode then
            set previous to current application's NSDictionary's dictionaryWithContentsOfFile:backupPath
            if previous is missing value then error "还没有可恢复的图标位置。"
            set movedCount to 0
            repeat with i in desktopItems
                tell application "Finder" to set nm to name of i
                set oldPoint to previous's objectForKey:nm
                if oldPoint is not missing value then
                    set {oldX, oldY} to oldPoint as list
                    tell application "Finder" to set desktop position of i to {oldX as integer, oldY as integer}
                    set movedCount to movedCount + 1
                end if
            end repeat
            my writeStatus(statusPath, "已恢复 " & movedCount & " 个图标")
            return movedCount
        end if
        set sc to current application's NSScreen's screens()'s objectAtIndex:0
        set {{screenX, screenY}, {screenW, screenH}} to (sc's frame()) as list
        set {{visibleX, visibleY}, {visibleW, visibleH}} to (sc's visibleFrame()) as list
        set topInset to (screenY + screenH) - (visibleY + visibleH)
        set bottomLimit to screenY + screenH - visibleY - 65
        set yStart to round (topInset + 42)
        set xStart to round (visibleX + visibleW - 66)
        set xStep to 124
        set yStep to 112
        set nRows to ((bottomLimit - yStart) div yStep) + 1
        -- Folder lane on the left, exact file-format groups on the right.
        -- Keep two top-left rows for widgets and at least one grid column free in the center.
        set leftStart to round (visibleX + 66)
        set leftY to yStart + 2 * yStep
        set leftRows to nRows - 2
        set availableCols to ((xStart - leftStart) div xStep) + 1
        if leftRows < 1 or availableCols < 3 then error "屏幕空间不足，未更改桌面。"
        set folderNames to current application's NSMutableArray's array()
        set formatGroups to current application's NSMutableDictionary's dictionary()
        set previous to current application's NSMutableDictionary's dictionary()
        repeat with i in desktopItems
            tell application "Finder"
                set obj to contents of i
                set nm to name of obj
                set pt to desktop position of obj
                set isFolder to (class of obj is folder)
                try
                    set ext to name extension of obj
                on error
                    set ext to ""
                end try
            end tell
            if ext is missing value then set ext to ""
            previous's setObject:pt forKey:nm
            if isFolder then
                folderNames's addObject:nm
            else
                if ext is "" then set ext to ((current application's NSString's stringWithString:nm)'s pathExtension()) as text
                set ext to ((current application's NSString's stringWithString:ext)'s lowercaseString()) as text
                set groupKey to (my bucketFor(ext)) & "|" & ext
                set members to formatGroups's objectForKey:groupKey
                if members is missing value then
                    set members to current application's NSMutableArray's array()
                    formatGroups's setObject:members forKey:groupKey
                end if
                members's addObject:nm
            end if
        end repeat
        set sortedFolders to (folderNames's sortedArrayUsingSelector:"localizedStandardCompare:") as list
        set sortedKeys to ((formatGroups's allKeys())'s sortedArrayUsingSelector:"compare:") as list
        set leftCount to count of sortedFolders
        set nItems to count of desktopItems
        set rightCount to nItems - leftCount
        set leftCols to (leftCount + leftRows - 1) div leftRows
        set rightLimit to availableCols - leftCols - 2
        if rightLimit < 0 then error "文件夹过多，左右区域无法保留中间空间。请先归档部分文件。"
        set rightRows to leftRows
        set rightCols to my cellsForGroups(formatGroups, sortedKeys, rightRows)
        repeat while rightCols > rightLimit and rightRows < nRows
            set rightRows to rightRows + 1
            set rightCols to my cellsForGroups(formatGroups, sortedKeys, rightRows)
        end repeat
        if rightCols > rightLimit then error "右侧文件过多，无法完整排布。请先归档部分文件；不会移动或删除任何文件。"
        -- Build all target positions before writing anything.
        set targets to current application's NSMutableDictionary's dictionary()
        set k to 0
        repeat with nm in sortedFolders
            set xx to leftStart + (k div leftRows) * xStep
            set yy to leftY + (k mod leftRows) * yStep
            targets's setObject:{xx, yy} forKey:(contents of nm)
            set k to k + 1
        end repeat
        set rk to 0
        repeat with groupKey in sortedKeys
            set members to formatGroups's objectForKey:(contents of groupKey)
            set sortedMembers to (members's sortedArrayUsingSelector:"localizedStandardCompare:") as list
            set groupCount to count of sortedMembers
            set rk to my groupStart(rk, groupCount, rightRows)
            repeat with nm in sortedMembers
                set xx to xStart - (rk div rightRows) * xStep
                set yy to yStart + (rk mod rightRows) * yStep
                targets's setObject:{xx, yy} forKey:(contents of nm)
                set rk to rk + 1
            end repeat
        end repeat
        if testMode then return {nItems, leftCount, rightCount, leftRows, rightRows, leftCols, rightCols, sortedKeys}
        if not (previous's writeToFile:backupPath atomically:true) then error "无法保存整理前的位置，未更改桌面。"
        set k to 0
        repeat with i in desktopItems
            tell application "Finder" to set nm to name of (contents of i)
            set {xx, yy} to (targets's objectForKey:nm) as list
            tell application "Finder" to set desktop position of (contents of i) to {xx as integer, yy as integer}
            set k to k + 1
        end repeat
        my writeStatus(statusPath, "已整理 " & k & " 个图标（左侧文件夹 " & leftCount & "，右侧按格式 " & rightCount & "，共 " & (count of sortedKeys) & " 组），未移动文件或修改文件名")
        return k
    on error errMsg number errNum
        if testMode then error errMsg number errNum
        my writeStatus(statusPath, "未完成：" & errMsg & " (" & errNum & ")")
        display dialog "桌面整理未完成：" & return & errMsg buttons {"知道了"} default button 1 with title "桌面整理"
    end try
end run

on groupStart(cursorPos, groupCount, rowsPerColumn)
    -- Keep a format group within a column when it fits; bigger groups can span columns.
    set occupied to cursorPos mod rowsPerColumn
    if occupied > 0 and groupCount > rowsPerColumn - occupied then set cursorPos to cursorPos + rowsPerColumn - occupied
    return cursorPos
end groupStart

on cellsForGroups(groups, groupKeys, rowsPerColumn)
    set cursorPos to 0
    repeat with groupKey in groupKeys
        set groupCount to (groups's objectForKey:(contents of groupKey))'s |count|() as integer
        set cursorPos to (my groupStart(cursorPos, groupCount, rowsPerColumn)) + groupCount
    end repeat
    return (cursorPos + rowsPerColumn - 1) div rowsPerColumn
end cellsForGroups

on bucketFor(ext)
    ignoring case
        if ext is in {"blend", "blend1", "3dm", "3mf", "stl", "obj", "fbx", "step", "stp", "iges", "igs", "sldprt", "sldasm", "dwg", "dxf"} then return "1"
        if ext is in {"pdf", "doc", "docx", "ppt", "pptx", "xls", "xlsx", "md", "txt", "pages", "numbers", "key", "html"} then return "2"
        if ext is in {"png", "jpg", "jpeg", "heic", "webp", "gif", "tif", "tiff"} then return "3"
        if ext is in {"mp4", "mov", "m4v", "wav", "mp3", "aiff", "flac"} then return "4"
        if ext is in {"zip", "rar", "7z", "gz", "dmg"} then return "5"
        if ext is "app" then return "6"
        if ext is "" then return "8"
    end ignoring
    return "7"
end bucketFor

on writeStatus(p, msg)
    set s to current application's NSString's stringWithString:((current date) as text & " | " & msg)
    s's writeToFile:p atomically:true encoding:(current application's NSUTF8StringEncoding) |error|:(missing value)
end writeStatus
