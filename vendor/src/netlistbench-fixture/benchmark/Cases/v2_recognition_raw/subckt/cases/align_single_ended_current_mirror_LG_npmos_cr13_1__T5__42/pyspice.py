from PySpice.Spice.Netlist import Circuit
from PySpice.Spice.Netlist import SubCircuitFactory

circuit = Circuit('align_single_ended_current_mirror_LG_npmos_cr13_1')

class subckt_cr13_2(SubCircuitFactory):
    __name__ = 'cr13_2'
    __nodes__ = ('vbiasn', 'vbiasp')
    def __init__(self):
        super().__init__()
        self.M('M2', 'vbiasp', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='720n', w='1.44u')
        self.M('M0', 'vbiasn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='250n', w='960n')
        self.M('M3', 'vbiasp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='1u', w='960n')
        self.M('M1', 'vbiasn', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='180n', w='2.88u')

class subckt_lg_npmos(SubCircuitFactory):
    __name__ = 'lg_npmos'
    __nodes__ = ('biasn', 'vbiasn', 'vbiasp')
    def __init__(self):
        super().__init__()
        self.M('M4', 'vbiasp', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='130n', w='7.68u')
        self.M('M2', 'vbiasn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='500n', w='7.68u')
        self.M('M10', 'neta', 'biasn', 'gnd!', 'gnd!', 'nmos', l='500n', w='720n')
        self.M('M3', 'vbiasp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='180n', w='7.68u')
        self.M('M1', 'vbiasn', 'neta', 'vdd!', 'vdd!', 'pmos', l='500n', w='7.68u')
        self.M('M0', 'neta', 'neta', 'vdd!', 'vdd!', 'pmos', l='1u', w='7.68u')

class subckt_single_ended_current_mirror(SubCircuitFactory):
    __name__ = 'single_ended_current_mirror'
    __nodes__ = ('vbiasn', 'vinn', 'vinp', 'voutn')
    def __init__(self):
        super().__init__()
        self.M('M8', 'net9', 'net9', 'gnd!', 'gnd!', 'nmos', l='1u', w='3.84u')
        self.M('M7', 'voutn', 'net9', 'gnd!', 'gnd!', 'nmos', l='360n', w='360n')
        self.M('M3', 'net20', 'vinp', 'net16', 'gnd!', 'nmos', l='250n', w='1.44u')
        self.M('M0', 'net11', 'vinn', 'net16', 'gnd!', 'nmos', l='250n', w='5.76u')
        self.M('M4', 'net16', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='1u', w='360n')
        self.M('M6', 'net9', 'net11', 'vdd!', 'vdd!', 'pmos', l='180n', w='1.92u')
        self.M('M5', 'voutn', 'net20', 'vdd!', 'vdd!', 'pmos', l='500n', w='960n')
        self.M('M1', 'net20', 'net20', 'vdd!', 'vdd!', 'pmos', l='360n', w='3.84u')
        self.M('M2', 'net11', 'net11', 'vdd!', 'vdd!', 'pmos', l='500n', w='1.92u')

circuit.subcircuit(subckt_cr13_2())
circuit.subcircuit(subckt_lg_npmos())
circuit.subcircuit(subckt_single_ended_current_mirror())

circuit.X('IOTA', 'single_ended_current_mirror', 'lg_vbiasn', 'vinn', 'vinp', 'voutn')
circuit.X('ILG_NPMOS', 'lg_npmos', 'biasn', 'lg_vbiasn', 'lg_vbiasp')
circuit.X('IBCR13_2', 'cr13_2', 'biasn', 'vbiasp')

