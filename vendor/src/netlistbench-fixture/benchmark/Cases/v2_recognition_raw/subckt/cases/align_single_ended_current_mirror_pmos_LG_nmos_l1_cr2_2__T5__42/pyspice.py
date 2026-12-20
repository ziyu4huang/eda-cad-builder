from PySpice.Spice.Netlist import Circuit
from PySpice.Spice.Netlist import SubCircuitFactory

circuit = Circuit('align_single_ended_current_mirror_pmos_LG_nmos_l1_cr2_2')

class subckt_cr2_2_wilson(SubCircuitFactory):
    __name__ = 'cr2_2_wilson'
    __nodes__ = ('vbiasn', 'vbiasp')
    def __init__(self):
        super().__init__()
        self.R('R0', 'vbiasn', 'gnd!', '1.8k')
        self.M('M2', 'vbiasp', 'net12', 'vbiasn', 'gnd!', 'nmos', l='720n', w='3.84u')
        self.M('M0', 'net12', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='250n', w='720n')
        self.M('M3', 'vbiasp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='130n', w='480n')
        self.M('M1', 'net12', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='500n', w='960n')

class subckt_lg_nmos_l1(SubCircuitFactory):
    __name__ = 'lg_nmos_l1'
    __nodes__ = ('biasn', 'vbiasn', 'vbiasp')
    def __init__(self):
        super().__init__()
        self.M('M2', 'vbiasn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='180n', w='960n')
        self.M('M10', 'vbiasp', 'biasn', 'gnd!', 'gnd!', 'nmos', l='1u', w='480n')
        self.M('M1', 'vbiasn', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='180n', w='3.84u')
        self.M('M0', 'vbiasp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='250n', w='2.88u')

class subckt_single_ended_current_mirror_pmos(SubCircuitFactory):
    __name__ = 'single_ended_current_mirror_pmos'
    __nodes__ = ('vbiasp', 'vinn', 'vinp', 'voutp')
    def __init__(self):
        super().__init__()
        self.M('M3', 'voutp', 'net17', 'vdd!', 'vdd!', 'pmos', l='500n', w='1.44u')
        self.M('M2', 'net17', 'net17', 'vdd!', 'vdd!', 'pmos', l='500n', w='720n')
        self.M('M7', 'net9', 'vinn', 'net13', 'net22', 'pmos', l='500n', w='1.92u')
        self.M('M6', 'net15', 'vinp', 'net13', 'net22', 'pmos', l='250n', w='3.84u')
        self.M('M5', 'net13', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='1u', w='480n')
        self.M('M1', 'voutp', 'net9', 'gnd!', 'gnd!', 'nmos', l='1u', w='5.76u')
        self.M('M0', 'net17', 'net15', 'gnd!', 'gnd!', 'nmos', l='1u', w='2.88u')
        self.M('M9', 'net9', 'net9', 'gnd!', 'gnd!', 'nmos', l='500n', w='5.76u')
        self.M('M8', 'net15', 'net15', 'gnd!', 'gnd!', 'nmos', l='500n', w='1.92u')

circuit.subcircuit(subckt_cr2_2_wilson())
circuit.subcircuit(subckt_lg_nmos_l1())
circuit.subcircuit(subckt_single_ended_current_mirror_pmos())

circuit.X('IOTA', 'single_ended_current_mirror_pmos', 'lg_vbiasp', 'vinn', 'vinp', 'voutp')
circuit.X('ILG_NMOS_L1', 'lg_nmos_l1', 'biasn', 'lg_vbiasn', 'lg_vbiasp')
circuit.X('IBCR2_2_WILSON', 'cr2_2_wilson', 'biasn', 'vbiasp')

