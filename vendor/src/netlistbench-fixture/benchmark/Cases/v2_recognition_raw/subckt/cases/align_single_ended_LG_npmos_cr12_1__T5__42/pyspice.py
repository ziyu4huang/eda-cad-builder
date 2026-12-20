from PySpice.Spice.Netlist import Circuit
from PySpice.Spice.Netlist import SubCircuitFactory

circuit = Circuit('align_single_ended_LG_npmos_cr12_1')

class subckt_cr12_1(SubCircuitFactory):
    __name__ = 'cr12_1'
    __nodes__ = ('vbiasn',)
    def __init__(self):
        super().__init__()
        self.M('M0', 'vbiasn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='1u', w='360n')
        self.M('M1', 'net10', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='180n', w='1.92u')
        self.M('M2', 'vbiasn', 'net10', 'vdd!', 'vdd!', 'pmos', l='500n', w='7.68u')
        self.R('RF', 'vdd!', 'vbiasn', '27k')
        self.R('R0', 'vdd!', 'net10', '2.7k')

class subckt_lg_npmos(SubCircuitFactory):
    __name__ = 'lg_npmos'
    __nodes__ = ('biasn', 'vbiasn', 'vbiasp')
    def __init__(self):
        super().__init__()
        self.M('M4', 'vbiasp', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='720n', w='1.44u')
        self.M('M2', 'vbiasn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='130n', w='5.76u')
        self.M('M10', 'neta', 'biasn', 'gnd!', 'gnd!', 'nmos', l='250n', w='7.68u')
        self.M('M3', 'vbiasp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='1u', w='360n')
        self.M('M1', 'vbiasn', 'neta', 'vdd!', 'vdd!', 'pmos', l='360n', w='3.84u')
        self.M('M0', 'neta', 'neta', 'vdd!', 'vdd!', 'pmos', l='500n', w='960n')

class subckt_single_ended(SubCircuitFactory):
    __name__ = 'single_ended'
    __nodes__ = ('vbiasn', 'vinn', 'vinp', 'voutp')
    def __init__(self):
        super().__init__()
        self.M('M3', 'voutp', 'vinp', 'net16', 'gnd!', 'nmos', l='1u', w='480n')
        self.M('M0', 'vbiasp', 'vinn', 'net16', 'gnd!', 'nmos', l='250n', w='1.92u')
        self.M('M4', 'net16', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='1u', w='7.68u')
        self.M('M1', 'voutp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='1u', w='5.76u')
        self.M('M2', 'vbiasp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='500n', w='7.68u')

circuit.subcircuit(subckt_cr12_1())
circuit.subcircuit(subckt_lg_npmos())
circuit.subcircuit(subckt_single_ended())

circuit.X('IOTA', 'single_ended', 'lg_vbiasn', 'vinn', 'vinp', 'voutp')
circuit.X('ILG_NPMOS', 'lg_npmos', 'biasn', 'lg_vbiasn', 'lg_vbiasp')
circuit.X('IBCR12_1', 'cr12_1', 'biasn')

