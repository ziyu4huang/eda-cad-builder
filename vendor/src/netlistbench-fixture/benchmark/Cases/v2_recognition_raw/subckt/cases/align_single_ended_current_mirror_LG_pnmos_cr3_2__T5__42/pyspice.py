from PySpice.Spice.Netlist import Circuit
from PySpice.Spice.Netlist import SubCircuitFactory

circuit = Circuit('align_single_ended_current_mirror_LG_pnmos_cr3_2')

class subckt_cr3_2(SubCircuitFactory):
    __name__ = 'cr3_2'
    __nodes__ = ('vbiasn', 'vbiasp')
    def __init__(self):
        super().__init__()
        self.M('M3', 'vbiasp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='180n', w='1.44u')
        self.M('M1', 'vbiasn', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='720n', w='720n')
        self.R('R0', 'net15', 'gnd!', '1k')
        self.M('M0', 'vbiasn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='720n', w='960n')
        self.M('M2', 'vbiasp', 'vbiasn', 'net15', 'gnd!', 'nmos', l='360n', w='360n')

class subckt_lg_pnmos(SubCircuitFactory):
    __name__ = 'lg_pnmos'
    __nodes__ = ('biasp', 'vbiasn', 'vbiasp')
    def __init__(self):
        super().__init__()
        self.M('M1', 'vbiasn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='500n', w='480n')
        self.M('M0', 'vbiasp', 'net6', 'gnd!', 'gnd!', 'nmos', l='720n', w='3.84u')
        self.M('M8', 'net6', 'net6', 'gnd!', 'gnd!', 'nmos', l='720n', w='5.76u')
        self.M('M2', 'vbiasn', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='250n', w='1.92u')
        self.M('M3', 'vbiasp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='360n', w='360n')
        self.M('M10', 'net6', 'biasp', 'vdd!', 'vdd!', 'pmos', l='720n', w='5.76u')

class subckt_single_ended_current_mirror(SubCircuitFactory):
    __name__ = 'single_ended_current_mirror'
    __nodes__ = ('vbiasn', 'vinn', 'vinp', 'voutn')
    def __init__(self):
        super().__init__()
        self.M('M8', 'net9', 'net9', 'gnd!', 'gnd!', 'nmos', l='360n', w='1.92u')
        self.M('M7', 'voutn', 'net9', 'gnd!', 'gnd!', 'nmos', l='1u', w='3.84u')
        self.M('M3', 'net20', 'vinp', 'net16', 'gnd!', 'nmos', l='130n', w='720n')
        self.M('M0', 'net11', 'vinn', 'net16', 'gnd!', 'nmos', l='180n', w='2.88u')
        self.M('M4', 'net16', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='250n', w='3.84u')
        self.M('M6', 'net9', 'net11', 'vdd!', 'vdd!', 'pmos', l='130n', w='3.84u')
        self.M('M5', 'voutn', 'net20', 'vdd!', 'vdd!', 'pmos', l='1u', w='720n')
        self.M('M1', 'net20', 'net20', 'vdd!', 'vdd!', 'pmos', l='360n', w='480n')
        self.M('M2', 'net11', 'net11', 'vdd!', 'vdd!', 'pmos', l='130n', w='5.76u')

circuit.subcircuit(subckt_cr3_2())
circuit.subcircuit(subckt_lg_pnmos())
circuit.subcircuit(subckt_single_ended_current_mirror())

circuit.X('IOTA', 'single_ended_current_mirror', 'lg_vbiasn', 'vinn', 'vinp', 'voutn')
circuit.X('ILG_PNMOS', 'lg_pnmos', 'biasp', 'lg_vbiasn', 'lg_vbiasp')
circuit.X('IBCR3_2', 'cr3_2', 'biasn', 'biasp')

