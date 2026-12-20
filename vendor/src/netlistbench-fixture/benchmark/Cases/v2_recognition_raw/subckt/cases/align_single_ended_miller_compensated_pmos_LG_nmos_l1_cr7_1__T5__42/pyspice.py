from PySpice.Spice.Netlist import Circuit
from PySpice.Spice.Netlist import SubCircuitFactory

circuit = Circuit('align_single_ended_miller_compensated_pmos_LG_nmos_l1_cr7_1')

class subckt_cr7_1(SubCircuitFactory):
    __name__ = 'cr7_1'
    __nodes__ = ('vbiasn',)
    def __init__(self):
        super().__init__()
        self.R('R1', 'vbiasn', 'net7', '150')
        self.R('R0', 'vdd!', 'net7', '1.2k')
        self.R('RF', 'vdd!', 'vbiasn', '560')
        self.M('M1', 'net7', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='720n', w='480n')
        self.M('M0', 'vbiasn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='180n', w='1.92u')

class subckt_lg_nmos_l1(SubCircuitFactory):
    __name__ = 'lg_nmos_l1'
    __nodes__ = ('biasn', 'vbiasn', 'vbiasp')
    def __init__(self):
        super().__init__()
        self.M('M2', 'vbiasn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='180n', w='7.68u')
        self.M('M10', 'vbiasp', 'biasn', 'gnd!', 'gnd!', 'nmos', l='500n', w='480n')
        self.M('M1', 'vbiasn', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='250n', w='2.88u')
        self.M('M0', 'vbiasp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='500n', w='480n')

class subckt_single_ended_miller_compensated_pmos(SubCircuitFactory):
    __name__ = 'single_ended_miller_compensated_pmos'
    __nodes__ = ('vbiasp', 'vinn', 'vinp', 'voutp')
    def __init__(self):
        super().__init__()
        self.M('M13', 'voutp', 'net38', 'gnd!', 'gnd!', 'nmos', l='1u', w='960n')
        self.M('M9', 'net38', 'net35', 'gnd!', 'gnd!', 'nmos', l='180n', w='720n')
        self.M('M8', 'net35', 'net35', 'gnd!', 'gnd!', 'nmos', l='720n', w='480n')
        self.M('M12', 'voutp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='1u', w='360n')
        self.M('M11', 'net33', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='360n', w='7.68u')
        self.M('M10', 'net38', 'vinn', 'net33', 'net39', 'pmos', l='1u', w='960n')
        self.M('M7', 'net35', 'vinp', 'net33', 'net39', 'pmos', l='250n', w='960n')
        self.C('C2', 'voutp', 'net38', '1p')

circuit.subcircuit(subckt_cr7_1())
circuit.subcircuit(subckt_lg_nmos_l1())
circuit.subcircuit(subckt_single_ended_miller_compensated_pmos())

circuit.X('IOTA', 'single_ended_miller_compensated_pmos', 'lg_vbiasp', 'vinn', 'vinp', 'voutp')
circuit.X('ILG_NMOS_L1', 'lg_nmos_l1', 'biasn', 'lg_vbiasn', 'lg_vbiasp')
circuit.X('IBCR7_1', 'cr7_1', 'biasn')

