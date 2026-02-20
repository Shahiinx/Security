-- قفل التعديل (Plugin مستقل)

local function lock_edit_plugin(msg)

    local chat_id = msg.chat_id

    -- نتأكد الرسالة معدلة
    if msg.content and msg.content["@type"] == "messageText" and msg.edit_date ~= 0 then
        
        if Redis:get(Fast.."Lock:edit"..chat_id) then
            tdcli.deleteMessages(chat_id,{[1] = msg.id},true)
        end

    end

    return false
end

return {
    Fast = lock_edit_plugin
}