from PySpice.Spice.Netlist import Circuit
from PySpice.Spice.Netlist import SubCircuitFactory

circuit = Circuit('align_single_ended_miller_compensated_LG_pmos_l1_cr14_2')

class subckt_cr14_2(SubCircuitFactory):
    __name__ = 'cr14_2'
    __nodes__ = ('vbiasn', 'vbiasp')
    def __init__(self):
        super().__init__()
        self.M('M2', 'vbiasp', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='1u', w='1.92u')
        self.M('M0', 'net010', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='250n', w='5.76u')
        self.M('M3', 'vbiasp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='1u', w='360n')
        self.M('M1', 'vbiasn', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='180n', w='1.44u')
        self.R('R0', 'vbiasn', 'net010', '8.2k')

class subckt_lg_pmos_l1(SubCircuitFactory):
    __name__ = 'lg_pmos_l1'
    __nodes__ = ('biasp', 'vbiasn', 'vbiasp')
    def __init__(self):
        super().__init__()
        self.M('M0', 'vbiasp', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='180n', w='3.84u')
        self.M('M8', 'vbiasn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='500n', w='2.88u')
        self.M('M3', 'vbiasp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='250n', w='7.68u')
        self.M('M10', 'vbiasn', 'biasp', 'vdd!', 'vdd!', 'pmos', l='130n', w='480n')

class subckt_single_ended_miller_compensated(SubCircuitFactory):
    __name__ = 'single_ended_miller_compensated'
    __nodes__ = ('vbiasn', 'vinn', 'vinp', 'voutn')
    def __init__(self):
        super().__init__()
        self.M('M6', 'voutn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='500n', w='2.88u')
        self.M('M3', 'net011', 'vinp', 'net16', 'gnd!', 'nmos', l='250n', w='1.44u')
        self.M('M0', 'net07', 'vinn', 'net16', 'gnd!', 'nmos', l='130n', w='3.84u')
        self.M('M4', 'net16', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='1u', w='720n')
        self.M('M1', 'net011', 'net07', 'vdd!', 'vdd!', 'pmos', l='500n', w='480n')
        self.M('M2', 'net07', 'net07', 'vdd!', 'vdd!', 'pmos', l='720n', w='960n')
        self.M('M5', 'voutn', 'net011', 'vdd!', 'vdd!', 'pmos', l='180n', w='3.84u')
        self.C('C0', 'voutn', 'net011', '1p')

circuit.subcircuit(subckt_cr14_2())
circuit.subcircuit(subckt_lg_pmos_l1())
circuit.subcircuit(subckt_single_ended_miller_compensated())

circuit.X('IOTA', 'single_ended_miller_compensated', 'lg_vbiasn', 'vinn', 'vinp', 'voutn')
circuit.X('ILG_PMOS_L1', 'lg_pmos_l1', 'biasp', 'lg_vbiasn', 'lg_vbiasp')
circuit.X('IBCR14_2', 'cr14_2', 'biasn', 'biasp')

