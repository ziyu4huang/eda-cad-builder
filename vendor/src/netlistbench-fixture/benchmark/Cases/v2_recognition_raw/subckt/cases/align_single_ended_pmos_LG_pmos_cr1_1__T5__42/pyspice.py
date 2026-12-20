from PySpice.Spice.Netlist import Circuit
from PySpice.Spice.Netlist import SubCircuitFactory

circuit = Circuit('align_single_ended_pmos_LG_pmos_cr1_1')

class subckt_cr1_1(SubCircuitFactory):
    __name__ = 'cr1_1'
    __nodes__ = ('vbiasn',)
    def __init__(self):
        super().__init__()
        self.R('RF', 'vdd!', 'vbiasn', '22k')
        self.M('M0', 'vbiasn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='360n', w='1.44u')

class subckt_lg_pmos(SubCircuitFactory):
    __name__ = 'lg_pmos'
    __nodes__ = ('biasn', 'vbiasp')
    def __init__(self):
        super().__init__()
        self.M('M10', 'vbiasp', 'biasn', 'gnd!', 'gnd!', 'nmos', l='500n', w='480n')
        self.M('M3', 'vbiasp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='250n', w='7.68u')

class subckt_single_ended_pmos(SubCircuitFactory):
    __name__ = 'single_ended_pmos'
    __nodes__ = ('vbiasp', 'vinn', 'vinp', 'voutp')
    def __init__(self):
        super().__init__()
        self.M('M9', 'voutp', 'net12', 'gnd!', 'gnd!', 'nmos', l='360n', w='360n')
        self.M('M8', 'net12', 'net12', 'gnd!', 'gnd!', 'nmos', l='360n', w='720n')
        self.M('M7', 'voutp', 'vinn', 'net10', 'net14', 'pmos', l='130n', w='480n')
        self.M('M6', 'net12', 'vinp', 'net10', 'net14', 'pmos', l='250n', w='5.76u')
        self.M('M5', 'net10', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='130n', w='360n')

circuit.subcircuit(subckt_cr1_1())
circuit.subcircuit(subckt_lg_pmos())
circuit.subcircuit(subckt_single_ended_pmos())

circuit.X('IOTA', 'single_ended_pmos', 'lg_vbiasp', 'vinn', 'vinp', 'voutp')
circuit.X('ILG_PMOS', 'lg_pmos', 'biasn', 'lg_vbiasp')
circuit.X('IBCR1_1', 'cr1_1', 'biasn')

