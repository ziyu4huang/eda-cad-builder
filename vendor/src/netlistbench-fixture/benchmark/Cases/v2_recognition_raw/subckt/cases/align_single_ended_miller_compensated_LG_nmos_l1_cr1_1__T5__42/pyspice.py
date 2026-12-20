from PySpice.Spice.Netlist import Circuit
from PySpice.Spice.Netlist import SubCircuitFactory

circuit = Circuit('align_single_ended_miller_compensated_LG_nmos_l1_cr1_1')

class subckt_cr1_1(SubCircuitFactory):
    __name__ = 'cr1_1'
    __nodes__ = ('vbiasn',)
    def __init__(self):
        super().__init__()
        self.R('RF', 'vdd!', 'vbiasn', '180')
        self.M('M0', 'vbiasn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='720n', w='1.92u')

class subckt_lg_nmos_l1(SubCircuitFactory):
    __name__ = 'lg_nmos_l1'
    __nodes__ = ('biasn', 'vbiasn', 'vbiasp')
    def __init__(self):
        super().__init__()
        self.M('M2', 'vbiasn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='360n', w='360n')
        self.M('M10', 'vbiasp', 'biasn', 'gnd!', 'gnd!', 'nmos', l='1u', w='1.92u')
        self.M('M1', 'vbiasn', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='250n', w='5.76u')
        self.M('M0', 'vbiasp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='180n', w='2.88u')

class subckt_single_ended_miller_compensated(SubCircuitFactory):
    __name__ = 'single_ended_miller_compensated'
    __nodes__ = ('vbiasn', 'vinn', 'vinp', 'voutn')
    def __init__(self):
        super().__init__()
        self.M('M6', 'voutn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='180n', w='7.68u')
        self.M('M3', 'net011', 'vinp', 'net16', 'gnd!', 'nmos', l='180n', w='5.76u')
        self.M('M0', 'net07', 'vinn', 'net16', 'gnd!', 'nmos', l='180n', w='960n')
        self.M('M4', 'net16', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='720n', w='480n')
        self.M('M1', 'net011', 'net07', 'vdd!', 'vdd!', 'pmos', l='720n', w='720n')
        self.M('M2', 'net07', 'net07', 'vdd!', 'vdd!', 'pmos', l='500n', w='480n')
        self.M('M5', 'voutn', 'net011', 'vdd!', 'vdd!', 'pmos', l='360n', w='720n')
        self.C('C0', 'voutn', 'net011', '1p')

circuit.subcircuit(subckt_cr1_1())
circuit.subcircuit(subckt_lg_nmos_l1())
circuit.subcircuit(subckt_single_ended_miller_compensated())

circuit.X('IOTA', 'single_ended_miller_compensated', 'lg_vbiasn', 'vinn', 'vinp', 'voutn')
circuit.X('ILG_NMOS_L1', 'lg_nmos_l1', 'biasn', 'lg_vbiasn', 'lg_vbiasp')
circuit.X('IBCR1_1', 'cr1_1', 'biasn')

