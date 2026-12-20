from PySpice.Spice.Netlist import Circuit
from PySpice.Spice.Netlist import SubCircuitFactory

circuit = Circuit('align_single_ended_current_mirror_LG_nmos_cr16_1')

class subckt_cr16_1(SubCircuitFactory):
    __name__ = 'cr16_1'
    __nodes__ = ('vbiasp',)
    def __init__(self):
        super().__init__()
        self.R('R0', 'vdd!', 'net6', '33k')
        self.R('R1', 'vbiasp', 'gnd!', '18k')
        self.M('M2', 'vbiasp', 'vbiasp', 'net6', 'vdd!', 'pmos', l='500n', w='720n')

class subckt_lg_nmos(SubCircuitFactory):
    __name__ = 'lg_nmos'
    __nodes__ = ('biasp', 'vbiasn')
    def __init__(self):
        super().__init__()
        self.M('M8', 'vbiasn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='360n', w='3.84u')
        self.M('M10', 'vbiasn', 'biasp', 'vdd!', 'vdd!', 'pmos', l='180n', w='480n')

class subckt_single_ended_current_mirror(SubCircuitFactory):
    __name__ = 'single_ended_current_mirror'
    __nodes__ = ('vbiasn', 'vinn', 'vinp', 'voutn')
    def __init__(self):
        super().__init__()
        self.M('M8', 'net9', 'net9', 'gnd!', 'gnd!', 'nmos', l='180n', w='3.84u')
        self.M('M7', 'voutn', 'net9', 'gnd!', 'gnd!', 'nmos', l='1u', w='5.76u')
        self.M('M3', 'net20', 'vinp', 'net16', 'gnd!', 'nmos', l='130n', w='960n')
        self.M('M0', 'net11', 'vinn', 'net16', 'gnd!', 'nmos', l='130n', w='480n')
        self.M('M4', 'net16', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='360n', w='5.76u')
        self.M('M6', 'net9', 'net11', 'vdd!', 'vdd!', 'pmos', l='1u', w='5.76u')
        self.M('M5', 'voutn', 'net20', 'vdd!', 'vdd!', 'pmos', l='500n', w='360n')
        self.M('M1', 'net20', 'net20', 'vdd!', 'vdd!', 'pmos', l='360n', w='960n')
        self.M('M2', 'net11', 'net11', 'vdd!', 'vdd!', 'pmos', l='130n', w='2.88u')

circuit.subcircuit(subckt_cr16_1())
circuit.subcircuit(subckt_lg_nmos())
circuit.subcircuit(subckt_single_ended_current_mirror())

circuit.X('IOTA', 'single_ended_current_mirror', 'lg_vbiasn', 'vinn', 'vinp', 'voutn')
circuit.X('ILG_NMOS', 'lg_nmos', 'biasp', 'lg_vbiasn')
circuit.X('IBCR16_1', 'cr16_1', 'biasp')

