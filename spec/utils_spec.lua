local helper = require("spec.spec_helper")

-- Reference base64 encoder used only to build inputs for the decoder tests.
local B64_CHARS = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local function base64Encode(data)
    local out = {}
    for i = 1, #data, 3 do
        local b1, b2, b3 = string.byte(data, i, i + 2)
        local n = b1 * 65536 + (b2 or 0) * 256 + (b3 or 0)
        local c1 = math.floor(n / 262144) % 64
        local c2 = math.floor(n / 4096) % 64
        local c3 = math.floor(n / 64) % 64
        local c4 = n % 64
        out[#out + 1] = B64_CHARS:sub(c1 + 1, c1 + 1)
        out[#out + 1] = B64_CHARS:sub(c2 + 1, c2 + 1)
        out[#out + 1] = b2 and B64_CHARS:sub(c3 + 1, c3 + 1) or "="
        out[#out + 1] = b3 and B64_CHARS:sub(c4 + 1, c4 + 1) or "="
    end
    return table.concat(out)
end

local function xorEncrypt(plain, key)
    local out = {}
    for i = 1, #plain do
        local kb = string.byte(key, ((i - 1) % #key) + 1)
        out[i] = string.char((string.byte(plain, i) ~ kb) & 0xFF)
    end
    return table.concat(out)
end

describe("loader.lua pure utilities", function()
    local Utils

    before_each(function()
        Utils = helper.loadUtils()
    end)

    describe("fastBase64Decode", function()
        it("decodes standard base64 with no padding", function()
            assert.are.equal("Man", Utils.fastBase64Decode("TWFu"))
        end)

        it("decodes with one padding byte", function()
            assert.are.equal("Ma", Utils.fastBase64Decode("TWE="))
        end)

        it("decodes with two padding bytes", function()
            assert.are.equal("M", Utils.fastBase64Decode("TQ=="))
        end)

        it("round-trips arbitrary binary of varying lengths", function()
            for len = 0, 20 do
                local bytes = {}
                for i = 1, len do bytes[i] = string.char((i * 37) % 256) end
                local original = table.concat(bytes)
                assert.are.equal(original, Utils.fastBase64Decode(base64Encode(original)))
            end
        end)

        it("decodes json-like payloads", function()
            local payload = '{"a":1,"b":"xyz"}'
            assert.are.equal(payload, Utils.fastBase64Decode(base64Encode(payload)))
        end)
    end)

    describe("fastDecrypt", function()
        it("reverses base64+XOR encryption", function()
            local plain = "hello world"
            local key = "secret"
            local encrypted = base64Encode(xorEncrypt(plain, key))
            assert.are.equal(plain, Utils.fastDecrypt(encrypted, key))
        end)

        it("recovers a JSON list payload", function()
            local plain = '["123","456","789"]'
            local key = "abcdEFGH1234"
            local encrypted = base64Encode(xorEncrypt(plain, key))
            assert.are.equal(plain, Utils.fastDecrypt(encrypted, key))
        end)

        it("is symmetric across a range of key lengths", function()
            local plain = "The quick brown fox jumps over 13 lazy dogs."
            for keyLen = 1, 8 do
                local key = ("k"):rep(keyLen) .. tostring(keyLen)
                local encrypted = base64Encode(xorEncrypt(plain, key))
                assert.are.equal(plain, Utils.fastDecrypt(encrypted, key))
            end
        end)
    end)

    describe("cleanRichText", function()
        it("returns empty string for nil or empty input", function()
            assert.are.equal("", Utils.cleanRichText(nil))
            assert.are.equal("", Utils.cleanRichText(""))
        end)

        it("strips html-style tags", function()
            assert.are.equal("Gold", Utils.cleanRichText('<font color="#fff">Gold</font>'))
        end)

        it("collapses internal whitespace and trims ends", function()
            assert.are.equal("Neon Rainbow", Utils.cleanRichText("  Neon   Rainbow  "))
        end)

        it("handles tags mixed with whitespace", function()
            assert.are.equal("Big Mutation", Utils.cleanRichText("  <b>Big</b>   <i>Mutation</i>  "))
        end)

        it("leaves already-clean text unchanged", function()
            assert.are.equal("None", Utils.cleanRichText("None"))
        end)
    end)

    describe("parseGenValue", function()
        it("returns 0 for nil or empty input", function()
            assert.are.equal(0, Utils.parseGenValue(nil))
            assert.are.equal(0, Utils.parseGenValue(""))
        end)

        it("returns 0 when no number is present", function()
            assert.are.equal(0, Utils.parseGenValue("$/s"))
        end)

        it("parses plain numbers without suffixes", function()
            assert.are.equal(250, Utils.parseGenValue("$250/s"))
        end)

        it("applies k/m/b/t multipliers", function()
            assert.are.equal(1500, Utils.parseGenValue("$1.5k/s"))
            assert.are.equal(2000000, Utils.parseGenValue("$2m/s"))
            assert.are.equal(3500000000, Utils.parseGenValue("$3.5b/s"))
            assert.are.equal(1000000000000, Utils.parseGenValue("$1t/s"))
        end)

        it("is case-insensitive for suffixes", function()
            assert.are.equal(Utils.parseGenValue("$4M/s"), Utils.parseGenValue("$4m/s"))
        end)

        it("floors fractional results", function()
            assert.are.equal(1250, Utils.parseGenValue("$1.25k/s"))
        end)

        it("ignores surrounding whitespace and dollar signs", function()
            assert.are.equal(5000, Utils.parseGenValue("  $ 5k /s "))
        end)
    end)

    describe("formatNum", function()
        it("formats sub-thousand values as plain integers", function()
            assert.are.equal("$999/s", Utils.formatNum(999))
            assert.are.equal("$0/s", Utils.formatNum(0))
        end)

        it("formats thousands with K suffix", function()
            assert.are.equal("$1.50K/s", Utils.formatNum(1500))
        end)

        it("formats millions with M suffix", function()
            assert.are.equal("$2.00M/s", Utils.formatNum(2000000))
        end)

        it("formats billions with B suffix", function()
            assert.are.equal("$3.50B/s", Utils.formatNum(3500000000))
        end)

        it("formats trillions with T suffix", function()
            assert.are.equal("$1.00T/s", Utils.formatNum(1000000000000))
        end)

        it("picks the boundary bucket correctly", function()
            assert.are.equal("$1.00K/s", Utils.formatNum(1000))
            assert.are.equal("$1.00M/s", Utils.formatNum(1000000))
        end)
    end)

    describe("generateSignature", function()
        it("returns an RBX_-prefixed 8-hex-digit signature and a timestamp", function()
            local original = os.time
            os.time = function() return 1700000000 end
            local sig, ts = Utils.generateSignature()
            os.time = original

            assert.is_truthy(sig:match("^RBX_%x%x%x%x%x%x%x%x$"))
            assert.are.equal(1700000000 * 1000, ts)
        end)

        it("is deterministic for a fixed timestamp", function()
            local original = os.time
            os.time = function() return 1700000000 end
            local sig1 = Utils.generateSignature()
            local sig2 = Utils.generateSignature()
            os.time = original

            assert.are.equal(sig1, sig2)
        end)

        it("produces different signatures for different timestamps", function()
            local original = os.time
            os.time = function() return 1700000000 end
            local sigA = Utils.generateSignature()
            os.time = function() return 1700000123 end
            local sigB = Utils.generateSignature()
            os.time = original

            assert.are_not.equal(sigA, sigB)
        end)
    end)
end)
