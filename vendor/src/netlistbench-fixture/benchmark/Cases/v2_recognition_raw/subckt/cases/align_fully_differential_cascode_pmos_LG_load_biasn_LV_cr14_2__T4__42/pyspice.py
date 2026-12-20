from PySpice.Spice.Netlist import Circuit
from PySpice.Spice.Netlist import SubCircuitFactory

circuit = Circuit('align_fully_differential_cascode_pmos_LG_load_biasn_LV_cr14_2')

class subckt_cr14_2(SubCircuitFactory):
    __name__ = 'cr14_2'
    __nodes__ = ('vbiasn', 'vbiasp')
    def __init__(self):
        super().__init__()
        self.M('M2', 'vbiasp', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='500n', w='360n')
        self.M('M0', 'net010', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='1u', w='2.88u')
        self.M('M3', 'vbiasp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='360n', w='5.76u')
        self.M('M1', 'vbiasn', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='180n', w='7.68u')
        self.R('R0', 'vbiasn', 'net010', '1.2k')

class subckt_fully_differential_cascode_pmos(SubCircuitFactory):
    __name__ = 'fully_differential_cascode_pmos'
    __nodes__ = ('vbiasn1', 'vbiasn2', 'vbiasp', 'vinn', 'vinp')
    def __init__(self):
        super().__init__()
        self.M('M1', 'voutp2', 'vbiasn2', 'net17', 'gnd!', 'nmos', l='500n', w='1.44u')
        self.M('M0', 'voutp1', 'vbiasn2', 'net18', 'gnd!', 'nmos', l='360n', w='2.88u')
        self.M('M9', 'net18', 'vbiasn1', 'gnd!', 'gnd!', 'nmos', l='130n', w='960n')
        self.M('M8', 'net17', 'vbiasn1', 'gnd!', 'gnd!', 'nmos', l='360n', w='7.68u')
        self.M('M5', 'net13', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='180n', w='720n')
        self.M('M7', 'voutp1', 'vinn', 'net13', 'net20', 'pmos', l='130n', w='720n')
        self.M('M6', 'voutp2', 'vinp', 'net13', 'net20', 'pmos', l='360n', w='1.44u')

class subckt_lg_load_biasn_lv(SubCircuitFactory):
    __name__ = 'lg_load_biasn_lv'
    __nodes__ = ('vbiasn2', 'biasp')
    def __init__(self):
        super().__init__()
        self.M('M13', 'net9', 'vbiasn2', 'gnd!', 'gnd!', 'nmos', l='500n', w='2.88u')
        self.M('M15', 'vbiasn2', 'vbiasn2', 'net9', 'gnd!', 'nmos', l='500n', w='960n')
        self.M('M14', 'vbiasn2', 'biasp', 'vdd!', 'vdd!', 'pmos', l='130n', w='480n')

circuit.subcircuit(subckt_cr14_2())
circuit.subcircuit(subckt_fully_differential_cascode_pmos())
circuit.subcircuit(subckt_lg_load_biasn_lv())

circuit.X('IOTA', 'fully_differential_cascode_pmos', 'lg_vbiasn1', 'lg_vbiasn2', 'lg_vbiasp', 'vinn', 'vinp')
circuit.X('ILG_LOAD_BIASN_LV', 'lg_load_biasn_lv', 'biasp', 'lg_vbiasn2')
circuit.X('IBCR14_2', 'cr14_2', 'biasn', 'biasp')

