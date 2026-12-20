from PySpice.Spice.Netlist import Circuit
from PySpice.Spice.Netlist import SubCircuitFactory

circuit = Circuit('align_single_ended_miller_compensated_pmos_LG_pmos_l1_cr3_2')

class subckt_cr3_2(SubCircuitFactory):
    __name__ = 'cr3_2'
    __nodes__ = ('vbiasn', 'vbiasp')
    def __init__(self):
        super().__init__()
        self.M('M3', 'vbiasp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='500n', w='1.44u')
        self.M('M1', 'vbiasn', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='130n', w='480n')
        self.R('R0', 'net15', 'gnd!', '100k')
        self.M('M0', 'vbiasn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='1u', w='1.92u')
        self.M('M2', 'vbiasp', 'vbiasn', 'net15', 'gnd!', 'nmos', l='180n', w='5.76u')

class subckt_lg_pmos_l1(SubCircuitFactory):
    __name__ = 'lg_pmos_l1'
    __nodes__ = ('biasp', 'vbiasn', 'vbiasp')
    def __init__(self):
        super().__init__()
        self.M('M0', 'vbiasp', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='130n', w='7.68u')
        self.M('M8', 'vbiasn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='360n', w='1.92u')
        self.M('M3', 'vbiasp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='500n', w='5.76u')
        self.M('M10', 'vbiasn', 'biasp', 'vdd!', 'vdd!', 'pmos', l='250n', w='2.88u')

class subckt_single_ended_miller_compensated_pmos(SubCircuitFactory):
    __name__ = 'single_ended_miller_compensated_pmos'
    __nodes__ = ('vbiasp', 'vinn', 'vinp', 'voutp')
    def __init__(self):
        super().__init__()
        self.M('M13', 'voutp', 'net38', 'gnd!', 'gnd!', 'nmos', l='720n', w='7.68u')
        self.M('M9', 'net38', 'net35', 'gnd!', 'gnd!', 'nmos', l='360n', w='360n')
        self.M('M8', 'net35', 'net35', 'gnd!', 'gnd!', 'nmos', l='250n', w='7.68u')
        self.M('M12', 'voutp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='1u', w='360n')
        self.M('M11', 'net33', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='720n', w='720n')
        self.M('M10', 'net38', 'vinn', 'net33', 'net39', 'pmos', l='720n', w='720n')
        self.M('M7', 'net35', 'vinp', 'net33', 'net39', 'pmos', l='1u', w='2.88u')
        self.C('C2', 'voutp', 'net38', '1p')

circuit.subcircuit(subckt_cr3_2())
circuit.subcircuit(subckt_lg_pmos_l1())
circuit.subcircuit(subckt_single_ended_miller_compensated_pmos())

circuit.X('IOTA', 'single_ended_miller_compensated_pmos', 'lg_vbiasp', 'vinn', 'vinp', 'voutp')
circuit.X('ILG_PMOS_L1', 'lg_pmos_l1', 'biasp', 'lg_vbiasn', 'lg_vbiasp')
circuit.X('IBCR3_2', 'cr3_2', 'biasn', 'biasp')

