# Exact differential fixture for the closed-side and replacement gates.
from c1.separator.component_roots import RootPair, root_pairs
from c1.separator.representative_separation import CENTER, ROOT, SEPARATED, Representative, Separation
from c1.separator.tan_cuts import TanCut, closed_side_scan
from c1.theorem_tags.representative_payload_instances import (
    FiberRelationPayload, fiber_definition_statement, tan_direct_smoke,
)
from dynamics.ray_address import RayAddr


def main() raises:
    if not tan_direct_smoke():
        raise Error("Tan direct-route controls failed")
    var listed = List[Representative]()
    for addr in [
        RayAddr(1, 2), RayAddr(1, 6), RayAddr(5, 12), RayAddr(7, 12),
        RayAddr(9, 56), RayAddr(11, 56), RayAddr(15, 56), RayAddr(1, 4),
    ]:
        listed.append(Representative(addr))
    var centers = len(listed)
    var pairs = List[RootPair]()
    for period in range(2, 5):
        for p in root_pairs(period):
            pairs.append(p)
            listed.append(Representative(ROOT, p))
            listed.append(Representative(CENTER, p))
    var s = TanCut(RayAddr(5, 12), RayAddr(7, 12))
    var q = TanCut(RayAddr(9, 56), RayAddr(11, 56))
    var b = TanCut(RootPair(1, 2, 2))
    var a = TanCut(RootPair(3, 4, 3))
    var cases = List[List[TanCut]]()
    cases.append([s])
    cases.append([q])
    cases.append([b])
    cases.append([s, q])
    cases.append([q, s])
    cases.append([b, a])
    cases.append([s, s])
    var statement = fiber_definition_statement()
    for k in range(len(cases)):
        for i in range(centers):
            for j in range(len(listed)):
                var m = listed[i]
                var x = listed[j]
                var mask = 0
                var via_s = 0
                var via_b = 0
                for h in range(len(pairs)):
                    var payload = FiberRelationPayload(statement, m, x, Separation(SEPARATED, pairs[h]))
                    if payload.admits_replacement(cases[k]):
                        mask += 1 << h
                    if payload.admits_via_landing(cases[k], [s]):
                        via_s += 1 << h
                    if payload.admits_via_landing(cases[k], [b]):
                        via_b += 1 << h
                print(k, i, j, closed_side_scan(cases[k], m, x), mask, via_s, via_b)
