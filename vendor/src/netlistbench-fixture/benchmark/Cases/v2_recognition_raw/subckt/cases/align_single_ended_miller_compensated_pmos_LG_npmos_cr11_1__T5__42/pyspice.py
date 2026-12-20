from PySpice.Spice.Netlist import Circuit
from PySpice.Spice.Netlist import SubCircuitFactory

circuit = Circuit('align_single_ended_miller_compensated_pmos_LG_npmos_cr11_1')

class subckt_cr11_1(SubCircuitFactory):
    __name__ = 'cr11_1'
    __nodes__ = ('vbiasn',)
    def __init__(self):
        super().__init__()
        self.R('RF', 'vdd!', 'vbiasn', '2.2k')
        self.M('M1', 'net9', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='180n', w='1.92u')
        self.M('M0', 'vbiasn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='360n', w='960n')
        self.M('M3', 'net9', 'net9', 'vdd!', 'vdd!', 'pmos', l='250n', w='3.84u')
        self.M('M2', 'vbiasn', 'net9', 'vdd!', 'vdd!', 'pmos', l='360n', w='480n')

class subckt_lg_npmos(SubCircuitFactory):
    __name__ = 'lg_npmos'
    __nodes__ = ('biasn', 'vbiasn', 'vbiasp')
    def __init__(self):
        super().__init__()
        self.M('M4', 'vbiasp', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='180n', w='5.76u')
        self.M('M2', 'vbiasn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='1u', w='5.76u')
        self.M('M10', 'neta', 'biasn', 'gnd!', 'gnd!', 'nmos', l='180n', w='7.68u')
        self.M('M3', 'vbiasp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='1u', w='720n')
        self.M('M1', 'vbiasn', 'neta', 'vdd!', 'vdd!', 'pmos', l='130n', w='960n')
        self.M('M0', 'neta', 'neta', 'vdd!', 'vdd!', 'pmos', l='180n', w='960n')

class subckt_single_ended_miller_compensated_pmos(SubCircuitFactory):
    __name__ = 'single_ended_miller_compensated_pmos'
    __nodes__ = ('vbiasp', 'vinn', 'vinp', 'voutp')
    def __init__(self):
        super().__init__()
        self.M('M13', 'voutp', 'net38', 'gnd!', 'gnd!', 'nmos', l='360n', w='1.92u')
        self.M('M9', 'net38', 'net35', 'gnd!', 'gnd!', 'nmos', l='180n', w='480n')
        self.M('M8', 'net35', 'net35', 'gnd!', 'gnd!', 'nmos', l='130n', w='480n')
        self.M('M12', 'voutp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='720n', w='7.68u')
        self.M('M11', 'net33', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='250n', w='480n')
        self.M('M10', 'net38', 'vinn', 'net33', 'net39', 'pmos', l='360n', w='720n')
        self.M('M7', 'net35', 'vinp', 'net33', 'net39', 'pmos', l='500n', w='480n')
        self.C('C2', 'voutp', 'net38', '1p')

circuit.subcircuit(subckt_cr11_1())
circuit.subcircuit(subckt_lg_npmos())
circuit.subcircuit(subckt_single_ended_miller_compensated_pmos())

circuit.X('IOTA', 'single_ended_miller_compensated_pmos', 'lg_vbiasp', 'vinn', 'vinp', 'voutp')
circuit.X('ILG_NPMOS', 'lg_npmos', 'biasn', 'lg_vbiasn', 'lg_vbiasp')
circuit.X('IBCR11_1', 'cr11_1', 'biasn')

