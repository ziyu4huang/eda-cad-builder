from PySpice.Spice.Netlist import Circuit
from PySpice.Spice.Netlist import SubCircuitFactory

circuit = Circuit('align_single_ended_current_mirror_pmos_LG_pmos_cr11_1')

class subckt_cr11_1(SubCircuitFactory):
    __name__ = 'cr11_1'
    __nodes__ = ('vbiasn',)
    def __init__(self):
        super().__init__()
        self.R('RF', 'vdd!', 'vbiasn', '100')
        self.M('M1', 'net9', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='1u', w='1.44u')
        self.M('M0', 'vbiasn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='360n', w='360n')
        self.M('M3', 'net9', 'net9', 'vdd!', 'vdd!', 'pmos', l='1u', w='480n')
        self.M('M2', 'vbiasn', 'net9', 'vdd!', 'vdd!', 'pmos', l='1u', w='480n')

class subckt_lg_pmos(SubCircuitFactory):
    __name__ = 'lg_pmos'
    __nodes__ = ('biasn', 'vbiasp')
    def __init__(self):
        super().__init__()
        self.M('M10', 'vbiasp', 'biasn', 'gnd!', 'gnd!', 'nmos', l='720n', w='1.44u')
        self.M('M3', 'vbiasp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='250n', w='720n')

class subckt_single_ended_current_mirror_pmos(SubCircuitFactory):
    __name__ = 'single_ended_current_mirror_pmos'
    __nodes__ = ('vbiasp', 'vinn', 'vinp', 'voutp')
    def __init__(self):
        super().__init__()
        self.M('M3', 'voutp', 'net17', 'vdd!', 'vdd!', 'pmos', l='250n', w='960n')
        self.M('M2', 'net17', 'net17', 'vdd!', 'vdd!', 'pmos', l='130n', w='2.88u')
        self.M('M7', 'net9', 'vinn', 'net13', 'net22', 'pmos', l='130n', w='720n')
        self.M('M6', 'net15', 'vinp', 'net13', 'net22', 'pmos', l='720n', w='3.84u')
        self.M('M5', 'net13', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='360n', w='1.92u')
        self.M('M1', 'voutp', 'net9', 'gnd!', 'gnd!', 'nmos', l='130n', w='960n')
        self.M('M0', 'net17', 'net15', 'gnd!', 'gnd!', 'nmos', l='720n', w='960n')
        self.M('M9', 'net9', 'net9', 'gnd!', 'gnd!', 'nmos', l='1u', w='7.68u')
        self.M('M8', 'net15', 'net15', 'gnd!', 'gnd!', 'nmos', l='360n', w='360n')

circuit.subcircuit(subckt_cr11_1())
circuit.subcircuit(subckt_lg_pmos())
circuit.subcircuit(subckt_single_ended_current_mirror_pmos())

circuit.X('IOTA', 'single_ended_current_mirror_pmos', 'lg_vbiasp', 'vinn', 'vinp', 'voutp')
circuit.X('ILG_PMOS', 'lg_pmos', 'biasn', 'lg_vbiasp')
circuit.X('IBCR11_1', 'cr11_1', 'biasn')

