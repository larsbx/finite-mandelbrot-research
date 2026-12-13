# Versioned companion to atlas_dataset.mojo. Keep the legacy seven-section
# dataset stable for strict consumers. These are bounded finite witnesses;
# the proof-grade incidence gates and imported theorem ledger are unchanged.

from certificates.atlas_component_witness import component_witnesses_section
from certificates.atlas_rational_misiurewicz_witness import rational_misiurewicz_witnesses_section
from certificates.atlas_cascade_witness import cascade_witnesses_section
from entrypoints.json_text import field, obj


def main() raises:
    var sections = List[String]()
    sections.append(field("schema_version", "1"))
    sections.append(field("component_witnesses", component_witnesses_section()))
    sections.append(field("rational_misiurewicz_witnesses", rational_misiurewicz_witnesses_section()))
    sections.append(field("cascade_witnesses", cascade_witnesses_section()))
    print(obj(sections))
