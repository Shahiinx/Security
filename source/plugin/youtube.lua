function youtube(msg)

text = nil
if msg and msg.content and msg.content.text then
xname =  (Redis:get(Fast.."Name:Bot") or "روزا") 
text = msg.content.text.text
if text:match("^"..xname.." (.*)$") then
text = text:match("^"..xname.." (.*)$")
end
end

msg_chat_id = msg.chat_id
msg_id = msg.id

if tonumber(msg.sender_id.user_id) == tonumber(Fast) then
return false
end

function time_to_sec(time)
    local time_table = {}
    for i in string.gmatch(time, "%d+") do
        table.insert(time_table, i)
    end
    local hour = tonumber(time_table[1]) or 0
    local min = tonumber(time_table[2]) or 0
    local sec = tonumber(time_table[3]) or 0
    return hour*3600 + min*60 + sec
end

-- تعطيل اليوتيوب
if text == "تعطيل اليوتيوب" or text == "تعطيل يوتيوب" then
if not msg.Manger then
send(msg.chat_id,msg.id,'\n*• هذا الامر يخص  '..Controller_Num(6)..' * ',"md",true)  
return false 
end
Redis:set(Fast.."yt:lock"..msg.chat_id,true)
send(msg.chat_id,msg.id,'\n• تم تعطيل اليوتيوب ',"md",true)  
end

-- تفعيل اليوتيوب
if text == "تفعيل اليوتيوب" or text == "تفعيل يوتيوب" then
if not msg.Manger then
send(msg.chat_id,msg.id,'\n*• هذا الامر يخص  '..Controller_Num(6)..' * ',"md",true)  
return false 
end
Redis:del(Fast.."yt:lock"..msg.chat_id)
send(msg.chat_id,msg.id,'\n• تم تفعيل اليوتيوب ',"md",true)  
end

-- تحميل صوت بكلمة يوت
if text and text:match("^يوت (.*)$") then

if Redis:get(Fast.."yt:lock"..msg.chat_id) then
send(msg.chat_id,msg.id,'*• اليوتيوب معطل*',"md",true)  
return false 
end

local search = text:match("^يوت (.*)$")

local rep = msg.id/2097152/0.5
local m = json:decode(
https.request("https://api.telegram.org/bot"..Token.."/sendAnimation?chat_id="..msg_chat_id.."&animation=https://t.me/youtube7odabot/7951&reply_to_message_id="..rep)
).result.message_id

local se = https.request("https://anubis.fun/api/yt.php?q="..URL.escape(search))
local j = json:decode(se)

if not j.results or not j.results[1] then
send(msg_chat_id,msg_id,"• لم يتم العثور على نتائج","md",true)
return false
end

local link = "http://youtu.be/"..j.results[1].id
local title = j.results[1].title

title = title:gsub("]","")
title = title:gsub("[[]","")
title = title:gsub("/","-") 
title = title:gsub("\n","-") 
title = title:gsub("|","-") 
title = title:gsub("'","-") 
title = title:gsub('"',"-") 

local d = tostring(j.results[1].time)

if d:match("(%d+):(%d+):(%d+)") then
tti = d
elseif d:match("(%d+):(%d+)") then
tti = "00:"..d
else
tti = "00:00:00"
end

local dur = time_to_sec(tti)
local channel = j.results[1].ch
local thumb = j.results[1].image

local rand = math.random(1000,9999)
download(thumb,rand..'.png')

channel = channel:gsub("/","-") 
channel = channel:gsub("\n","-") 
channel = channel:gsub("|","-") 
channel = channel:gsub("'","-") 
channel = channel:gsub('"',"-") 

-- تحميل أفضل صوت
os.execute("yt-dlp -x --audio-format mp3 -f bestaudio "..link.." -o '"..title..".mp3'")

bot.sendAudio(
msg_chat_id,
msg_id,
'./'..title..'.mp3',
"["..title.."]("..link..")",
"md",
tostring(dur),
title,
channel,
"./"..rand..".png"
)

https.request("https://api.telegram.org/bot"..Token.."/deleteMessage?chat_id="..msg_chat_id.."&message_id="..m)

sleep(2)
os.remove(title..".mp3")
os.remove(rand..".png")

end

end

return {Fast = youtube}
