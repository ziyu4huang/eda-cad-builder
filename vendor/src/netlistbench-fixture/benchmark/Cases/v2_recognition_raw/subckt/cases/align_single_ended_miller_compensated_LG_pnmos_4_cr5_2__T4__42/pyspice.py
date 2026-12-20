from PySpice.Spice.Netlist import Circuit
from PySpice.Spice.Netlist import SubCircuitFactory

circuit = Circuit('align_single_ended_miller_compensated_LG_pnmos_4_cr5_2')

class subckt_cr5_2(SubCircuitFactory):
    __name__ = 'cr5_2'
    __nodes__ = ('vbiasn', 'vbiasp')
    def __init__(self):
        super().__init__()
        self.M('M5', 'net014', 'net014', 'gnd!', 'gnd!', 'nmos', l='500n', w='2.88u')
        self.M('M4', 'net15', 'net014', 'gnd!', 'gnd!', 'nmos', l='250n', w='720n')
        self.M('M2', 'vbiasp', 'vbiasn', 'net15', 'gnd!', 'nmos', l='720n', w='480n')
        self.M('M0', 'vbiasn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='360n', w='480n')
        self.M('M6', 'net014', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='360n', w='360n')
        self.M('M3', 'vbiasp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='720n', w='5.76u')
        self.M('M1', 'vbiasn', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='500n', w='360n')

class subckt_lg_pnmos_4(SubCircuitFactory):
    __name__ = 'lg_pnmos_4'
    __nodes__ = ('biasp', 'vbiasn', 'vbiasp')
    def __init__(self):
        super().__init__()
        self.M('M1', 'vbiasn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='1u', w='480n')
        self.M('M0', 'vbiasp', 'net6', 'gnd!', 'gnd!', 'nmos', l='1u', w='960n')
        self.M('M8', 'net6', 'net6', 'gnd!', 'gnd!', 'nmos', l='500n', w='7.68u')
        self.M('M2', 'vbiasn', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='250n', w='960n')
        self.M('M3', 'vbiasp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='500n', w='3.84u')
        self.M('M10', 'net6', 'biasp', 'vdd!', 'vdd!', 'pmos', l='360n', w='5.76u')

class subckt_single_ended_miller_compensated(SubCircuitFactory):
    __name__ = 'single_ended_miller_compensated'
    __nodes__ = ('vbiasn', 'vinn', 'vinp', 'voutn')
    def __init__(self):
        super().__init__()
        self.M('M6', 'voutn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='360n', w='5.76u')
        self.M('M3', 'net011', 'vinp', 'net16', 'gnd!', 'nmos', l='180n', w='1.44u')
        self.M('M0', 'net07', 'vinn', 'net16', 'gnd!', 'nmos', l='500n', w='7.68u')
        self.M('M4', 'net16', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='500n', w='1.92u')
        self.M('M1', 'net011', 'net07', 'vdd!', 'vdd!', 'pmos', l='1u', w='3.84u')
        self.M('M2', 'net07', 'net07', 'vdd!', 'vdd!', 'pmos', l='180n', w='7.68u')
        self.M('M5', 'voutn', 'net011', 'vdd!', 'vdd!', 'pmos', l='360n', w='480n')
        self.C('C0', 'voutn', 'net011', '1p')

circuit.subcircuit(subckt_cr5_2())
circuit.subcircuit(subckt_lg_pnmos_4())
circuit.subcircuit(subckt_single_ended_miller_compensated())

circuit.X('IOTA', 'single_ended_miller_compensated', 'lg_vbiasn', 'vinn', 'vinp', 'voutn')
circuit.X('ILG_PNMOS_4', 'lg_pnmos_4', 'biasp', 'lg_vbiasn', 'lg_vbiasp')
circuit.X('IBCR5_2', 'cr5_2', 'biasn', 'biasp')

