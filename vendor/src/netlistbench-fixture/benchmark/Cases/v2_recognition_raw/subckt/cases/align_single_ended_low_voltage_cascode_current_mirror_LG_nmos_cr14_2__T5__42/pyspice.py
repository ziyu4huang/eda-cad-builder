from PySpice.Spice.Netlist import Circuit
from PySpice.Spice.Netlist import SubCircuitFactory

circuit = Circuit('align_single_ended_low_voltage_cascode_current_mirror_LG_nmos_cr14_2')

class subckt_cr14_2(SubCircuitFactory):
    __name__ = 'cr14_2'
    __nodes__ = ('vbiasn', 'vbiasp')
    def __init__(self):
        super().__init__()
        self.M('M2', 'vbiasp', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='180n', w='360n')
        self.M('M0', 'net010', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='130n', w='1.44u')
        self.M('M3', 'vbiasp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='250n', w='2.88u')
        self.M('M1', 'vbiasn', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='1u', w='720n')
        self.R('R0', 'vbiasn', 'net010', '1.5k')

class subckt_lg_nmos(SubCircuitFactory):
    __name__ = 'lg_nmos'
    __nodes__ = ('biasp', 'vbiasn')
    def __init__(self):
        super().__init__()
        self.M('M8', 'vbiasn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='1u', w='7.68u')
        self.M('M10', 'vbiasn', 'biasp', 'vdd!', 'vdd!', 'pmos', l='1u', w='360n')

class subckt_single_ended_low_voltage_cascode_current_mirror(SubCircuitFactory):
    __name__ = 'single_ended_low_voltage_cascode_current_mirror'
    __nodes__ = ('vbiasn', 'vinn', 'vinp', 'voutp')
    def __init__(self):
        super().__init__()
        self.M('M3', 'voutp', 'vinp', 'net13', 'gnd!', 'nmos', l='130n', w='360n')
        self.M('M0', 'net11', 'vinn', 'net13', 'gnd!', 'nmos', l='130n', w='7.68u')
        self.M('M4', 'net13', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='130n', w='720n')
        self.M('M6', 'net11', 'net18', 'net19', 'vdd!', 'pmos', l='500n', w='480n')
        self.M('M5', 'voutp', 'net18', 'net20', 'vdd!', 'pmos', l='1u', w='1.44u')
        self.M('M1', 'net20', 'net11', 'vdd!', 'vdd!', 'pmos', l='360n', w='7.68u')
        self.M('M2', 'net19', 'net11', 'vdd!', 'vdd!', 'pmos', l='130n', w='720n')

circuit.subcircuit(subckt_cr14_2())
circuit.subcircuit(subckt_lg_nmos())
circuit.subcircuit(subckt_single_ended_low_voltage_cascode_current_mirror())

circuit.X('IOTA', 'single_ended_low_voltage_cascode_current_mirror', 'lg_vbiasn', 'vinn', 'vinp', 'voutp')
circuit.X('ILG_NMOS', 'lg_nmos', 'biasp', 'lg_vbiasn')
circuit.X('IBCR14_2', 'cr14_2', 'biasn', 'biasp')

