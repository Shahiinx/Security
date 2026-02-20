function neda(msg)
    text = nil
    if msg and msg.content and msg.content.text then
        xname = (Redis:get(Fast.."Name:Bot") or "روزا")
        text = msg.content.text.text
        if text:match("^"..xname.." (.*)$") then
            text = text:match("^"..xname.." (.*)$")
        end
    end
    if tonumber(msg.sender_id.user_id) == tonumber(Fast) then
        return false
    end
    if text then
        local neww = Redis:get(Fast.."Get:Reides:Commands:Group"..msg.chat_id..":"..text)
                    or Redis:get(Fast.."All:Get:Reides:Commands:Group"..text)
        if neww then
            text = neww or text
        end
    end

    -- تفعيل وتعطيل النداء
    if text == "تفعيل النداء" or text == "تفعيل الندا" then
        if not msg.Manger then
            return send(msg.chat_id,msg.id,'\n*•  هذا الامر يخص '..Controller_Num(6)..' * ',"md",true)
        end
        Redis:set(Fast..'tag_mem'..msg.chat_id,true)
        send(msg.chat_id,msg.id,'\n • تم تفعيل النداء')
    end

    if text == "تعطيل النداء" or text == "تفعيل الالنداء" then
        if not msg.Manger then
            return send(msg.chat_id,msg.id,'\n*•  هذا الامر يخص '..Controller_Num(6)..' * ',"md",true)
        end
        Redis:del(Fast..'tag_mem'..msg.chat_id)
        send(msg.chat_id,msg.id,'\n • تم تعطيل النداء')
    end

    -- قائمة الرسائل باللهجة السورية
    local messages = {
        "• يا هلا بالغالي، تعا شوفنا 😍 :",
        "• وحشتنا كتير يا بطل، تعال 🥰 :",
        "• هلا وغلا فيك، وينك عنّا 🤗 :",
        "• حضورك بيخلينا نفرح 💖 :",
        "• يا هلا بأطيب شخص 💐 :",
        "• وينك يا زعيم؟ تعا شوفنا 😎 :",
        "• شو الأخبار؟ تعال شاركنا 🫶 :",
        "• عالريحة يا غالي 😍، تعا :",
        "• نور المكان بوجودك 💫 :",
        "• يا هلا بالحبيب، وينك؟ 🥳 :",
        "• تعا شوفنا يا عمري 🤩 :",
        "• شو رأيك تشاركنا شوي 😄 :",
        "• يا هلا والله، مكانك فاضي 😘 :",
        "• كتير اشتقنالك، تعا لعنا 💖 :",
        "• مرحبا بالغالي، تعا ننبسط سوا 🫶 :"
    }

    -- تنفيذ النداء
    if text == "نداء" then
        if not Redis:get(Fast.."tag_mem"..msg.chat_id) then
            return bot.sendText(msg.chat_id,msg.id,"* النداء معطل*","md",true)
        end

        local Info_Members = bot.searchChatMembers(msg.chat_id, "*", 200)
        local List_Members = Info_Members.members

        if #List_Members == 0 then return end

        -- اختيار عضو عشوائي
        local NumRand = math.random(1, #List_Members)
        local user = List_Members[NumRand].member_id.user_id
        local UserInfo = bot.getUser(user)

        -- اختيار رسالة عشوائية من القائمة
        local msgRand = messages[math.random(1,#messages)]
        local listTow = msgRand.." \n ["..FlterBio(UserInfo.first_name).."](tg://user?id="..UserInfo.id..")"

        return send(msg.chat_id,0,listTow,"md",true)
    end
end

return {Fast = neda}