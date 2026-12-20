from PySpice.Spice.Netlist import Circuit
from PySpice.Spice.Netlist import SubCircuitFactory

circuit = Circuit('align_single_ended_low_voltage_cascode_current_mirror_LG_npmos_cr11_1')

class subckt_cr11_1(SubCircuitFactory):
    __name__ = 'cr11_1'
    __nodes__ = ('vbiasn',)
    def __init__(self):
        super().__init__()
        self.R('RF', 'vdd!', 'vbiasn', '100k')
        self.M('M1', 'net9', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='250n', w='480n')
        self.M('M0', 'vbiasn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='360n', w='960n')
        self.M('M3', 'net9', 'net9', 'vdd!', 'vdd!', 'pmos', l='360n', w='1.92u')
        self.M('M2', 'vbiasn', 'net9', 'vdd!', 'vdd!', 'pmos', l='720n', w='3.84u')

class subckt_lg_npmos(SubCircuitFactory):
    __name__ = 'lg_npmos'
    __nodes__ = ('biasn', 'vbiasn', 'vbiasp')
    def __init__(self):
        super().__init__()
        self.M('M4', 'vbiasp', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='720n', w='7.68u')
        self.M('M2', 'vbiasn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='130n', w='3.84u')
        self.M('M10', 'neta', 'biasn', 'gnd!', 'gnd!', 'nmos', l='500n', w='2.88u')
        self.M('M3', 'vbiasp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='250n', w='720n')
        self.M('M1', 'vbiasn', 'neta', 'vdd!', 'vdd!', 'pmos', l='360n', w='5.76u')
        self.M('M0', 'neta', 'neta', 'vdd!', 'vdd!', 'pmos', l='500n', w='960n')

class subckt_single_ended_low_voltage_cascode_current_mirror(SubCircuitFactory):
    __name__ = 'single_ended_low_voltage_cascode_current_mirror'
    __nodes__ = ('vbiasn', 'vinn', 'vinp', 'voutp')
    def __init__(self):
        super().__init__()
        self.M('M3', 'voutp', 'vinp', 'net13', 'gnd!', 'nmos', l='1u', w='7.68u')
        self.M('M0', 'net11', 'vinn', 'net13', 'gnd!', 'nmos', l='1u', w='1.92u')
        self.M('M4', 'net13', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='500n', w='5.76u')
        self.M('M6', 'net11', 'net18', 'net19', 'vdd!', 'pmos', l='250n', w='960n')
        self.M('M5', 'voutp', 'net18', 'net20', 'vdd!', 'pmos', l='360n', w='480n')
        self.M('M1', 'net20', 'net11', 'vdd!', 'vdd!', 'pmos', l='180n', w='5.76u')
        self.M('M2', 'net19', 'net11', 'vdd!', 'vdd!', 'pmos', l='500n', w='480n')

circuit.subcircuit(subckt_cr11_1())
circuit.subcircuit(subckt_lg_npmos())
circuit.subcircuit(subckt_single_ended_low_voltage_cascode_current_mirror())

circuit.X('IOTA', 'single_ended_low_voltage_cascode_current_mirror', 'lg_vbiasn', 'vinn', 'vinp', 'voutp')
circuit.X('ILG_NPMOS', 'lg_npmos', 'biasn', 'lg_vbiasn', 'lg_vbiasp')
circuit.X('IBCR11_1', 'cr11_1', 'biasn')

