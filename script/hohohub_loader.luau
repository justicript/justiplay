-- Legacy alias — do not delete.
-- Loaders already deployed in the wild still fetch this exact URL, so it must keep
-- forwarding to the current loader. New one-liner points at justiplay_loader.luau.
local urls = {
    "https://raw.githubusercontent.com/justicript/justiplay/main/script/justiplay_loader.luau",
    "https://cdn.jsdelivr.net/gh/justicript/justiplay@main/script/justiplay_loader.luau",
    "https://justiplay-cdn.sigmundprivate.workers.dev/script/justiplay_loader.luau",
}
local winner = nil
local launched, finished, t0 = 0, 0, os.clock()
while not winner and (os.clock() - t0) < 15 do
    if launched < #urls and (launched == 0 or finished >= launched or (os.clock() - t0) >= launched * 2) then
        launched = launched + 1
        local u = urls[launched]
        task.spawn(function()
            local ok, s = pcall(function() return game:HttpGet(u) end)
            if ok and type(s) == "string" and #s > 200 and not string.find(string.lower(string.sub(s, 1, 256)), "rate limit", 1, true) then
                winner = winner or s
            end
            finished = finished + 1
        end)
    end
    if launched >= #urls and finished >= launched then break end
    task.wait(0.05)
end
if winner then loadstring(winner)() end
