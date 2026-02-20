function tags_system(msg)
local text = nil
if msg and msg.content and msg.content.text then
    text = msg.content.text.text
end

if tonumber(msg.sender_id.user_id) == tonumber(Fast) then
    return false
end

local chat_id = msg.chat_id
local msg_id = msg.id
local user_id = msg.sender_id.user_id

--====================--
-- بدء اضافة تاك
--====================--

if text == "اضف تاك" then
    if not msg.Manger then
        return send(chat_id,msg_id,"• هذا الامر يخص المدير")
    end

    Redis:set(Fast.."tag:add:step:"..chat_id..":"..user_id,"name")
    return send(chat_id,msg_id,"• ارسل اسم التاك الان")
end

-- استقبال اسم التاك
if Redis:get(Fast.."tag:add:step:"..chat_id..":"..user_id) == "name" then
    Redis:set(Fast.."tag:add:name:"..chat_id..":"..user_id,text)
    Redis:set(Fast.."tag:add:step:"..chat_id..":"..user_id,"user")
    return send(chat_id,msg_id,"• ارسل المعرف الان (مثال: @username)")
end

-- استقبال المعرف
if Redis:get(Fast.."tag:add:step:"..chat_id..":"..user_id) == "user" then
    if not text:match("^@[%w_]+$") then
        return send(chat_id,msg_id,"• ارسل معرف صحيح يبدأ بـ @")
    end

    local name = Redis:get(Fast.."tag:add:name:"..chat_id..":"..user_id)

    Redis:set(Fast.."tag:name:"..chat_id..":"..name,text)
    Redis:sadd(Fast.."tags:list:"..chat_id,name)

    Redis:del(Fast.."tag:add:step:"..chat_id..":"..user_id)
    Redis:del(Fast.."tag:add:name:"..chat_id..":"..user_id)

    return send(chat_id,msg_id,"• تم حفظ التاك\n• "..name.." ↔ "..text)
end

--====================--
-- مسح تاك
--====================--

if text and text:match("^مسح تاك (.+)$") then
    if not msg.Manger then
        return send(chat_id,msg_id,"• هذا الامر يخص المدير")
    end

    local name = text:match("^مسح تاك (.+)$")

    Redis:del(Fast.."tag:name:"..chat_id..":"..name)
    Redis:srem(Fast.."tags:list:"..chat_id,name)

    return send(chat_id,msg_id,"• تم مسح التاك")
end

--====================--
-- فحص التاكات (شغال دائماً)
--====================--

if text then
    local names = Redis:smembers(Fast.."tags:list:"..chat_id)
    if names then
        for i = 1, #names do
            local pattern = "(%f[%w]"..names[i].."%f[%W])"
            if text:match(pattern) then
                local user = Redis:get(Fast.."tag:name:"..chat_id..":"..names[i])
                if user then
                    -- هنا نرسل الرسالة مع التاك
                    local safe_user = user:gsub("_","\\_")
                    send(chat_id,msg_id,"*نادوك يا غالي* "..safe_user,"md")
                    return false
                end
            end
        end
    end
end

end

return {Fast = tags_system}