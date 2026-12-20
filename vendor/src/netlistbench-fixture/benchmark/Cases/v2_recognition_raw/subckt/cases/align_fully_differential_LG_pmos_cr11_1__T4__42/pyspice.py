from PySpice.Spice.Netlist import Circuit
from PySpice.Spice.Netlist import SubCircuitFactory

circuit = Circuit('align_fully_differential_LG_pmos_cr11_1')

class subckt_cr11_1(SubCircuitFactory):
    __name__ = 'cr11_1'
    __nodes__ = ('vbiasn',)
    def __init__(self):
        super().__init__()
        self.R('RF', 'vdd!', 'vbiasn', '4.7k')
        self.M('M1', 'net9', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='500n', w='5.76u')
        self.M('M0', 'vbiasn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='180n', w='480n')
        self.M('M3', 'net9', 'net9', 'vdd!', 'vdd!', 'pmos', l='180n', w='960n')
        self.M('M2', 'vbiasn', 'net9', 'vdd!', 'vdd!', 'pmos', l='720n', w='2.88u')

class subckt_fully_differential(SubCircuitFactory):
    __name__ = 'fully_differential'
    __nodes__ = ('vbiasn', 'vbiasp', 'vinn', 'vinp', 'voutn', 'voutp')
    def __init__(self):
        super().__init__()
        self.M('M1', 'voutn', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='500n', w='360n')
        self.M('M2', 'voutp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='360n', w='2.88u')
        self.M('M4', 'net14', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='130n', w='7.68u')
        self.M('M3', 'voutn', 'vinp', 'net14', 'gnd!', 'nmos', l='500n', w='2.88u')
        self.M('M0', 'voutp', 'vinn', 'net14', 'gnd!', 'nmos', l='130n', w='1.44u')

class subckt_lg_pmos(SubCircuitFactory):
    __name__ = 'lg_pmos'
    __nodes__ = ('biasn', 'vbiasp')
    def __init__(self):
        super().__init__()
        self.M('M10', 'vbiasp', 'biasn', 'gnd!', 'gnd!', 'nmos', l='360n', w='480n')
        self.M('M3', 'vbiasp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='1u', w='1.92u')

circuit.subcircuit(subckt_cr11_1())
circuit.subcircuit(subckt_fully_differential())
circuit.subcircuit(subckt_lg_pmos())

circuit.X('IOTA', 'fully_differential', 'lg_vbiasn', 'lg_vbiasp', 'vinn', 'vinp', 'voutn', 'voutp')
circuit.X('ILG_PMOS', 'lg_pmos', 'biasn', 'lg_vbiasp')
circuit.X('IBCR11_1', 'cr11_1', 'biasn')

