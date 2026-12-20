from PySpice.Spice.Netlist import Circuit
from PySpice.Spice.Netlist import SubCircuitFactory

circuit = Circuit('align_single_ended_telescopic_pmos_LG_load_biasn_LV_cr14_2')

class subckt_cr14_2(SubCircuitFactory):
    __name__ = 'cr14_2'
    __nodes__ = ('vbiasn', 'vbiasp')
    def __init__(self):
        super().__init__()
        self.M('M2', 'vbiasp', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='360n', w='720n')
        self.M('M0', 'net010', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='720n', w='480n')
        self.M('M3', 'vbiasp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='180n', w='1.92u')
        self.M('M1', 'vbiasn', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='1u', w='480n')
        self.R('R0', 'vbiasn', 'net010', '1k')

class subckt_lg_load_biasn_lv(SubCircuitFactory):
    __name__ = 'lg_load_biasn_lv'
    __nodes__ = ('vbiasn2', 'biasp')
    def __init__(self):
        super().__init__()
        self.M('M13', 'net9', 'vbiasn2', 'gnd!', 'gnd!', 'nmos', l='250n', w='480n')
        self.M('M15', 'vbiasn2', 'vbiasn2', 'net9', 'gnd!', 'nmos', l='250n', w='1.92u')
        self.M('M14', 'vbiasn2', 'biasp', 'vdd!', 'vdd!', 'pmos', l='1u', w='1.44u')

class subckt_single_ended_telescopic_pmos(SubCircuitFactory):
    __name__ = 'single_ended_telescopic_pmos'
    __nodes__ = ('vbiasn2', 'vbiasp', 'vinn', 'vinp', 'voutp')
    def __init__(self):
        super().__init__()
        self.M('M1', 'net14', 'vbiasn2', 'net013', 'gnd!', 'nmos', l='720n', w='360n')
        self.M('M0', 'voutp', 'vbiasn2', 'net10', 'gnd!', 'nmos', l='250n', w='720n')
        self.M('M9', 'net10', 'net14', 'gnd!', 'gnd!', 'nmos', l='360n', w='3.84u')
        self.M('M8', 'net013', 'net14', 'gnd!', 'gnd!', 'nmos', l='500n', w='5.76u')
        self.M('M5', 'net12', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='250n', w='1.92u')
        self.M('M7', 'voutp', 'vinn', 'net12', 'net19', 'pmos', l='130n', w='3.84u')
        self.M('M6', 'net14', 'vinp', 'net12', 'net19', 'pmos', l='1u', w='720n')

circuit.subcircuit(subckt_cr14_2())
circuit.subcircuit(subckt_lg_load_biasn_lv())
circuit.subcircuit(subckt_single_ended_telescopic_pmos())

circuit.X('IOTA', 'single_ended_telescopic_pmos', 'lg_vbiasn2', 'lg_vbiasp', 'vinn', 'vinp', 'voutp')
circuit.X('ILG_LOAD_BIASN_LV', 'lg_load_biasn_lv', 'biasp', 'lg_vbiasn2')
circuit.X('IBCR14_2', 'cr14_2', 'biasn', 'biasp')

