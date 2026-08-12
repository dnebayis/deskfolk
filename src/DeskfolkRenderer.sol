// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import { Base64 } from "@openzeppelin/contracts/utils/Base64.sol";
import { Strings } from "@openzeppelin/contracts/utils/Strings.sol";
import { IMandateRegistry } from "./interfaces/IMandateRegistry.sol";

contract DeskfolkRenderer {
    using Strings for uint256;

    IMandateRegistry public immutable mandates;

    string[8] private faceColors =
        ["#f1c7a5", "#c98f65", "#8d5b3d", "#f0b48a", "#6f422e", "#dca77d", "#a76f4f", "#f5d3b8"];
    string[8] private faceNames =
        ["Porcelain", "Copper", "Umber", "Peach", "Espresso", "Honey", "Sienna", "Almond"];
    string[8] private hairNames = [
        "Side Part",
        "Cloud Curls",
        "Silver Crop",
        "High Puff",
        "Power Bob",
        "Buzz Cut",
        "Wild Fringe",
        "Bald & Bold"
    ];
    string[6] private eyeNames =
        ["Focused", "Round Glasses", "Shades", "Monocle", "Sleepy", "Laser Focus"];
    string[5] private mouthNames = ["Smirk", "Grin", "Deadpan", "Surprised", "Moustache"];
    string[6] private clothingNames =
        ["Navy Suit", "Plum Blazer", "Teal Jacket", "Burgundy Knit", "Charcoal Vest", "Tan Trench"];
    string[5] private deskNames =
        ["Walnut Desk", "Steel Desk", "Rosewood Desk", "Oak Desk", "Midnight Desk"];
    string[5] private monitorNames =
        ["Dual Charts", "Tall Terminal", "Tiny Ticker", "Triple Screen", "CRT Stack"];
    string[6] private objectNames =
        ["Coffee Mug", "Desk Plant", "Lucky Cat", "Red Phone", "Paper Stack", "Rubber Duck"];
    string[5] private backgroundNames =
        ["Night Office", "Warm Office", "Blue Hour", "Archive Room", "Corner Window"];
    string[6] private suitColors =
        ["#273248", "#463753", "#34504a", "#5b3a42", "#2f3b3a", "#6a5740"];
    string[5] private mandateColors = ["#87a58c", "#7891a8", "#9986aa", "#b88768", "#b8bcc3"];
    string[5] private mandateNames = ["SGOV", "SPY", "QQQ", "SOXX", "SLV"];

    constructor(address mandates_) {
        mandates = IMandateRegistry(mandates_);
    }

    function tokenURI(uint256 tokenId, uint256 seed) external view returns (string memory) {
        (uint256 face, uint256 hair, uint256 eyes, uint256 mouth, uint256 clothing) =
            _personTraits(seed);
        (uint256 desk, uint256 monitor, uint256 object_, uint256 background) = _deskTraits(seed);
        bool active = mandates.isActive(tokenId);
        uint8 lane = active ? mandates.mandateOf(tokenId) : 0;

        string memory attributes = string.concat(
            '[{"trait_type":"Face","value":"',
            faceNames[face],
            '"},{"trait_type":"Hair","value":"',
            hairNames[hair],
            '"},{"trait_type":"Eyes","value":"',
            eyeNames[eyes],
            '"},{"trait_type":"Expression","value":"',
            mouthNames[mouth],
            '"},{"trait_type":"Clothing","value":"',
            clothingNames[clothing],
            '"},{"trait_type":"Desk","value":"',
            deskNames[desk],
            '"},{"trait_type":"Monitor","value":"',
            monitorNames[monitor],
            '"},{"trait_type":"Office Object","value":"',
            objectNames[object_],
            '"},{"trait_type":"Background","value":"',
            backgroundNames[background],
            '"},{"trait_type":"Mandate","value":"',
            active ? mandateNames[lane] : "Inactive",
            '"}]'
        );
        string memory json = string.concat(
            '{"name":"Deskfolk #',
            tokenId.toString(),
            '","description":"A handcrafted onchain fund manager at a 32x32 trading desk.","image":"data:image/svg+xml;base64,',
            Base64.encode(bytes(svg(tokenId, seed))),
            '","attributes":',
            attributes,
            "}"
        );
        return string.concat("data:application/json;base64,", Base64.encode(bytes(json)));
    }

    function svg(uint256 tokenId, uint256 seed) public view returns (string memory) {
        (uint256 face, uint256 hair, uint256 eyes, uint256 mouth, uint256 clothing) =
            _personTraits(seed);
        (uint256 desk, uint256 monitor, uint256 object_, uint256 background) = _deskTraits(seed);
        bool active = mandates.isActive(tokenId);
        uint8 lane = active ? mandates.mandateOf(tokenId) : 0;
        string memory accent = active ? mandateColors[lane] : "#747b78";

        return string.concat(
            '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32" shape-rendering="crispEdges">',
            _background(background),
            _monitors(monitor, accent, seed),
            _officeObject(object_),
            _clothing(clothing, accent),
            _face(face),
            _hair(hair),
            _eyes(eyes),
            _mouth(mouth),
            _desk(desk),
            "</svg>"
        );
    }

    function _personTraits(uint256 seed)
        internal
        pure
        returns (uint256 face, uint256 hair, uint256 eyes, uint256 mouth, uint256 clothing)
    {
        face = seed % 8;
        hair = (seed >> 8) % 8;
        eyes = (seed >> 16) % 6;
        mouth = (seed >> 24) % 5;
        clothing = (seed >> 32) % 6;
    }

    function _deskTraits(uint256 seed)
        internal
        pure
        returns (uint256 desk, uint256 monitor, uint256 object_, uint256 background)
    {
        desk = (seed >> 40) % 5;
        monitor = (seed >> 48) % 5;
        object_ = (seed >> 56) % 6;
        background = (seed >> 64) % 5;
    }

    function _background(uint256 style) internal pure returns (string memory) {
        string[5] memory wall = ["#252827", "#35312b", "#28323a", "#302d32", "#263437"];
        string[5] memory trim = ["#3b403e", "#51483d", "#3c4a55", "#49434b", "#3b5054"];
        return string.concat(
            '<rect width="32" height="32" fill="',
            wall[style],
            '"/>',
            '<rect y="4" width="32" height="1" fill="',
            trim[style],
            '"/>',
            '<rect y="21" width="32" height="1" fill="',
            trim[style],
            '"/>'
        );
    }

    function _monitors(uint256 style, string memory accent, uint256 seed)
        internal
        pure
        returns (string memory)
    {
        uint256 notch = 4 + (seed >> 72) % 4;
        string memory chart = string.concat(
            '<path d="M3 10h2V',
            notch.toString(),
            'h2v3h2" fill="none" stroke="',
            accent,
            '" stroke-width="1"/><path d="M24 9h2V7h2" fill="none" stroke="',
            accent,
            '" stroke-width="1"/>'
        );
        if (style == 1) {
            return string.concat(
                '<rect x="2" y="5" width="7" height="14" fill="#151918"/><rect x="3" y="6" width="5" height="11" fill="#303735"/>',
                chart
            );
        }
        if (style == 2) {
            return string.concat(
                '<rect x="2" y="8" width="9" height="7" fill="#151918"/><rect x="3" y="9" width="7" height="4" fill="#303735"/><rect x="23" y="7" width="7" height="6" fill="#151918"/>',
                chart
            );
        }
        if (style == 3) {
            return string.concat(
                '<rect x="1" y="6" width="8" height="8" fill="#151918"/><rect x="23" y="5" width="8" height="8" fill="#151918"/><rect x="25" y="14" width="6" height="5" fill="#151918"/>',
                chart
            );
        }
        if (style == 4) {
            return string.concat(
                '<rect x="1" y="5" width="10" height="8" fill="#171a19"/><rect x="2" y="6" width="8" height="5" fill="#39403e"/><rect x="23" y="6" width="8" height="9" fill="#171a19"/>',
                chart
            );
        }
        return string.concat(
            '<rect x="1" y="6" width="10" height="9" fill="#151918"/><rect x="2" y="7" width="8" height="6" fill="#303735"/><rect x="22" y="6" width="9" height="9" fill="#151918"/><rect x="23" y="7" width="7" height="6" fill="#303735"/>',
            chart
        );
    }

    function _face(uint256 style) internal view returns (string memory) {
        return string.concat(
            '<rect x="10" y="10" width="2" height="7" fill="',
            faceColors[style],
            '"/>',
            '<rect x="20" y="10" width="2" height="7" fill="',
            faceColors[style],
            '"/>',
            '<rect x="11" y="7" width="10" height="13" fill="',
            faceColors[style],
            '"/>',
            '<rect x="13" y="20" width="6" height="3" fill="',
            faceColors[style],
            '"/>',
            '<rect x="15" y="15" width="2" height="2" fill="#9b674e"/>'
        );
    }

    function _hair(uint256 style) internal pure returns (string memory) {
        string[7] memory color =
            ["#171615", "#4d3024", "#bab6ad", "#30211d", "#6a3c2f", "#242424", "#9c6a35"];
        if (style == 7) return '<rect x="12" y="7" width="8" height="1" fill="#b18469"/>';
        if (style == 1) {
            return string.concat(
                '<rect x="10" y="6" width="12" height="4" fill="',
                color[style],
                '"/><rect x="9" y="8" width="3" height="5" fill="',
                color[style],
                '"/><rect x="20" y="8" width="3" height="5" fill="',
                color[style],
                '"/>'
            );
        }
        if (style == 3) {
            return string.concat(
                '<rect x="12" y="4" width="8" height="5" fill="',
                color[style],
                '"/><rect x="10" y="7" width="12" height="3" fill="',
                color[style],
                '"/>'
            );
        }
        if (style == 4) {
            return string.concat(
                '<rect x="10" y="6" width="12" height="4" fill="',
                color[style],
                '"/><rect x="10" y="9" width="2" height="8" fill="',
                color[style],
                '"/><rect x="20" y="9" width="2" height="8" fill="',
                color[style],
                '"/>'
            );
        }
        if (style == 5) {
            return
                string.concat(
                    '<rect x="11" y="7" width="10" height="2" fill="', color[style], '"/>'
                );
        }
        if (style == 6) {
            return string.concat(
                '<rect x="10" y="6" width="12" height="4" fill="',
                color[style],
                '"/><rect x="12" y="9" width="3" height="2" fill="',
                color[style],
                '"/>'
            );
        }
        return string.concat(
            '<rect x="11" y="6" width="10" height="4" fill="',
            color[style],
            '"/><rect x="10" y="8" width="3" height="5" fill="',
            color[style],
            '"/>'
        );
    }

    function _eyes(uint256 style) internal pure returns (string memory) {
        if (style == 1) {
            return '<rect x="11" y="12" width="4" height="3" fill="#252a29"/><rect x="17" y="12" width="4" height="3" fill="#252a29"/><rect x="15" y="13" width="2" height="1" fill="#252a29"/><rect x="12" y="13" width="2" height="1" fill="#d9e0dc"/><rect x="18" y="13" width="2" height="1" fill="#d9e0dc"/>';
        }
        if (style == 2) {
            return '<rect x="11" y="12" width="10" height="3" fill="#171918"/><rect x="12" y="13" width="3" height="1" fill="#575f5c"/><rect x="18" y="13" width="2" height="1" fill="#575f5c"/>';
        }
        if (style == 3) {
            return '<rect x="11" y="12" width="4" height="3" fill="#4c4940"/><rect x="12" y="13" width="2" height="1" fill="#e1ddd0"/><rect x="18" y="13" width="2" height="1" fill="#262828"/><rect x="20" y="11" width="1" height="5" fill="#b99b62"/>';
        }
        if (style == 4) {
            return '<rect x="12" y="14" width="3" height="1" fill="#302724"/><rect x="18" y="14" width="3" height="1" fill="#302724"/>';
        }
        if (style == 5) {
            return '<rect x="12" y="12" width="3" height="2" fill="#b86457"/><rect x="18" y="12" width="3" height="2" fill="#b86457"/><rect x="13" y="12" width="1" height="1" fill="#f2c57f"/><rect x="19" y="12" width="1" height="1" fill="#f2c57f"/>';
        }
        return '<rect x="12" y="13" width="2" height="2" fill="#24201f"/><rect x="18" y="13" width="2" height="2" fill="#24201f"/><rect x="12" y="13" width="1" height="1" fill="#eee6d8"/><rect x="18" y="13" width="1" height="1" fill="#eee6d8"/>';
    }

    function _mouth(uint256 style) internal pure returns (string memory) {
        if (style == 0) {
            return '<rect x="14" y="18" width="5" height="1" fill="#713f37"/><rect x="18" y="17" width="1" height="1" fill="#713f37"/>';
        }
        if (style == 1) {
            return '<rect x="13" y="17" width="6" height="2" fill="#f1e5d3"/><rect x="14" y="19" width="4" height="1" fill="#713f37"/>';
        }
        if (style == 2) return '<rect x="14" y="18" width="4" height="1" fill="#713f37"/>';
        if (style == 3) {
            return '<rect x="15" y="17" width="3" height="3" fill="#6b3934"/><rect x="16" y="18" width="1" height="1" fill="#2c2020"/>';
        }
        return '<rect x="13" y="17" width="3" height="2" fill="#3a2823"/><rect x="17" y="17" width="3" height="2" fill="#3a2823"/><rect x="15" y="18" width="3" height="1" fill="#3a2823"/>';
    }

    function _clothing(uint256 style, string memory accent) internal view returns (string memory) {
        return string.concat(
            '<rect x="8" y="23" width="16" height="9" fill="',
            suitColors[style],
            '"/>',
            '<rect x="6" y="26" width="4" height="6" fill="',
            suitColors[style],
            '"/>',
            '<rect x="22" y="26" width="4" height="6" fill="',
            suitColors[style],
            '"/>',
            '<path d="M12 23h4l-3 5zM20 23h-4l3 5z" fill="#d8d1c2"/>',
            '<rect x="15" y="25" width="2" height="5" fill="',
            accent,
            '"/>'
        );
    }

    function _officeObject(uint256 style) internal pure returns (string memory) {
        if (style == 0) {
            return '<rect x="3" y="19" width="4" height="4" fill="#c8b58e"/><rect x="7" y="20" width="2" height="2" fill="#c8b58e"/><rect x="4" y="18" width="2" height="1" fill="#eee7d6"/>';
        }
        if (style == 1) {
            return '<rect x="26" y="17" width="2" height="6" fill="#77543d"/><rect x="24" y="16" width="3" height="3" fill="#668268"/><rect x="27" y="14" width="3" height="4" fill="#739273"/>';
        }
        if (style == 2) {
            return '<rect x="2" y="18" width="6" height="5" fill="#d8c9aa"/><rect x="3" y="17" width="2" height="2" fill="#d8c9aa"/><rect x="6" y="17" width="2" height="2" fill="#d8c9aa"/><rect x="4" y="19" width="1" height="1" fill="#2d2b29"/><rect x="6" y="19" width="1" height="1" fill="#2d2b29"/>';
        }
        if (style == 3) {
            return '<rect x="25" y="18" width="5" height="4" fill="#a24e48"/><rect x="26" y="16" width="3" height="2" fill="#a24e48"/><rect x="24" y="21" width="7" height="2" fill="#6f3633"/>';
        }
        if (style == 4) {
            return '<rect x="2" y="18" width="7" height="2" fill="#d7d0bd"/><rect x="3" y="20" width="7" height="2" fill="#b9b29f"/><rect x="2" y="22" width="8" height="1" fill="#8f897a"/>';
        }
        return '<rect x="26" y="19" width="5" height="3" fill="#d6b448"/><rect x="27" y="18" width="3" height="2" fill="#e0c45e"/><rect x="30" y="19" width="1" height="1" fill="#b8892f"/><rect x="27" y="19" width="1" height="1" fill="#2a2925"/>';
    }

    function _desk(uint256 style) internal pure returns (string memory) {
        string[5] memory colors = ["#664c36", "#4a5555", "#5b4148", "#726447", "#34465c"];
        return string.concat(
            '<rect y="28" width="32" height="4" fill="',
            colors[style],
            '"/>',
            '<rect y="28" width="32" height="1" fill="#201c19"/>',
            '<rect x="3" y="31" width="4" height="1" fill="#1b1d1c"/><rect x="25" y="31" width="4" height="1" fill="#1b1d1c"/>'
        );
    }
}
