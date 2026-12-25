# representative_payloads.mojo
#
# Prints, for each component of ray period at most PERIOD, its portrait type and
# whether the orbit-portrait import is admitted; for each listed representative, the ray type its payloads carry and
# whether the landing and trivial-fiber imports are admitted; then, for two
# search bounds, how many fiber-definition payloads on pairs are admitted
# (pixi run representative-payloads). See
# docs/C1_representative_payload_instances.md for what admission asserts.

from c1.separator.component_roots import root_pairs
from c1.separator.representative_separation import CENTER, MISIUREWICZ, ROOT, Representative, SeparatorPrefix
from c1.theorem_tags.representative_payload_instances import (
    fiber_relation_payload, landing_payload, portrait_payload, trivial_fiber_payload,
)
from dynamics.ray_address import RayAddr

comptime PERIOD = 4
comptime DENOMINATOR = 14


def shown(x: Representative) -> String:
    if x.kind == MISIUREWICZ:
        return "misiurewicz:" + String(x.ray.num) + "/" + String(x.ray.den)
    var name = String(x.pair.lo) + "," + String(x.pair.hi) + "/" + String(x.pair.den())
    return ("root:" if x.kind == ROOT else "center:") + name


def main() raises:
    var listed = List[Representative]()
    for period in range(1, PERIOD + 1):
        for p in root_pairs(period):
            var portrait = portrait_payload(p)
            print(
                "portrait:" + String(p.lo) + "," + String(p.hi) + "/" + String(p.den()),
                portrait.portrait.orbit_period, portrait.portrait.ray_period, portrait.portrait.valence,
                "paired" if portrait.admissible() else "-",
            )
            listed.append(Representative(ROOT, p))
            listed.append(Representative(CENTER, p))
    for den in range(2, DENOMINATOR + 1, 2):
        for num in range(1, den):
            if RayAddr(num, den).normalized():
                listed.append(Representative(RayAddr(num, den)))
    for x in listed:
        var landing = landing_payload(x)
        var fiber = trivial_fiber_payload(x)
        print(
            shown(x), landing.ray_type.preperiod, landing.ray_type.period,
            "landing" if landing.admissible() else "-", "trivial-fiber" if fiber.admissible() else "-",
        )
    for bound in [3, 7]:
        var prefix = SeparatorPrefix(bound)
        var admitted = 0
        for i in range(len(listed)):
            for j in range(i + 1, len(listed)):
                if fiber_relation_payload(listed[i], listed[j], prefix).admissible():
                    admitted += 1
        print("bound", bound, "admitted", admitted)
