from PySpice.Spice.Netlist import Circuit
from PySpice.Spice.Netlist import SubCircuitFactory

circuit = Circuit('align_single_ended_cascode_current_mirror_LG_load_biasn_LV_cr13_1')

class subckt_cr13_2(SubCircuitFactory):
    __name__ = 'cr13_2'
    __nodes__ = ('vbiasn', 'vbiasp')
    def __init__(self):
        super().__init__()
        self.M('M2', 'vbiasp', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='720n', w='480n')
        self.M('M0', 'vbiasn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='250n', w='960n')
        self.M('M3', 'vbiasp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='250n', w='7.68u')
        self.M('M1', 'vbiasn', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='130n', w='480n')

class subckt_lg_load_biasn_lv(SubCircuitFactory):
    __name__ = 'lg_load_biasn_lv'
    __nodes__ = ('vbiasn2', 'biasp')
    def __init__(self):
        super().__init__()
        self.M('M13', 'net9', 'vbiasn2', 'gnd!', 'gnd!', 'nmos', l='1u', w='5.76u')
        self.M('M15', 'vbiasn2', 'vbiasn2', 'net9', 'gnd!', 'nmos', l='130n', w='1.44u')
        self.M('M14', 'vbiasn2', 'biasp', 'vdd!', 'vdd!', 'pmos', l='1u', w='360n')

class subckt_single_ended_cascode_current_mirror(SubCircuitFactory):
    __name__ = 'single_ended_cascode_current_mirror'
    __nodes__ = ('vbiasn', 'vbiasn2', 'vbiasp2', 'vinn', 'vinp')
    def __init__(self):
        super().__init__()
        self.M('M12', 'net12', 'vbiasp2', 'net37', 'vdd!', 'pmos', l='720n', w='960n')
        self.M('M11', 'net23', 'vbiasp2', 'net36', 'vdd!', 'pmos', l='130n', w='720n')
        self.M('M10', 'net10', 'vbiasp2', 'net35', 'vdd!', 'pmos', l='500n', w='720n')
        self.M('M9', 'voutn', 'vbiasp2', 'net34', 'vdd!', 'pmos', l='250n', w='2.88u')
        self.M('M2', 'net37', 'net12', 'vdd!', 'vdd!', 'pmos', l='360n', w='5.76u')
        self.M('M1', 'net36', 'net23', 'vdd!', 'vdd!', 'pmos', l='180n', w='7.68u')
        self.M('M6', 'net35', 'net12', 'vdd!', 'vdd!', 'pmos', l='720n', w='1.44u')
        self.M('M5', 'net34', 'net23', 'vdd!', 'vdd!', 'pmos', l='720n', w='960n')
        self.M('M14', 'net10', 'vbiasn2', 'net33', 'gnd!', 'nmos', l='180n', w='720n')
        self.M('M13', 'voutn', 'vbiasn2', 'net31', 'gnd!', 'nmos', l='1u', w='1.44u')
        self.M('M3', 'net23', 'vinp', 'net17', 'gnd!', 'nmos', l='360n', w='1.44u')
        self.M('M0', 'net12', 'vinn', 'net17', 'gnd!', 'nmos', l='360n', w='7.68u')
        self.M('M4', 'net17', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='360n', w='360n')
        self.M('M8', 'net33', 'net10', 'gnd!', 'gnd!', 'nmos', l='1u', w='3.84u')
        self.M('M7', 'net31', 'net10', 'gnd!', 'gnd!', 'nmos', l='180n', w='1.44u')

circuit.subcircuit(subckt_cr13_2())
circuit.subcircuit(subckt_lg_load_biasn_lv())
circuit.subcircuit(subckt_single_ended_cascode_current_mirror())

circuit.X('IOTA', 'single_ended_cascode_current_mirror', 'lg_vbiasn', 'lg_vbiasn2', 'lg_vbiasp2', 'vinn', 'vinp')
circuit.X('ILG_LOAD_BIASN_LV', 'lg_load_biasn_lv', 'biasp', 'lg_vbiasn2')
circuit.X('IBCR13_2', 'cr13_2', 'biasn', 'biasp')

