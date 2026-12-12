# X-Gloves v3.1 assets (clean topology, uploaded 2026-11-21)
Same design, pieces, joints and bounds as v3 (V3_ASSET_IDS.md). Built by make_gauntlets_v31.py.
Model (GLB, 72 pieces + Wrist marker): 96313548726701
| Atlas | Color | Normal | Roughness | Metalness |
|---|---|---|---|---|
| BaseGlove | 139691410966864 | 135480100497968 | 71975963595115 | 90191370987376 |
| AwkGlove | 139958534519863 | 91178241984212 | 70540152704358 | 130280812641800 (was Reviewing at upload) |
| BaseCuff | 77174314550334 | 101232584874466 | 98737844197660 | 84120652295147 |
| AwkCuff | 101665238006784 | 133201531308006 | 112424977773359 | 127993422979721 |

Topology audit (topology_audit.py, all 72 pieces): poles with 6+ edges 1416 -> 24, fan triangles 17584 -> 1632,
game triangles 127416 -> 126456. Before/after renders: v31_compare/cmp_back.jpg, cmp_cuff.jpg.
