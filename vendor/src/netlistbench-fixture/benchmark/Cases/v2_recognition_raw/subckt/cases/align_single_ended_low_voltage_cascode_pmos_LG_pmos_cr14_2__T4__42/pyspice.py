from PySpice.Spice.Netlist import Circuit
from PySpice.Spice.Netlist import SubCircuitFactory

circuit = Circuit('align_single_ended_low_voltage_cascode_pmos_LG_pmos_cr14_2')

class subckt_cr14_2(SubCircuitFactory):
    __name__ = 'cr14_2'
    __nodes__ = ('vbiasn', 'vbiasp')
    def __init__(self):
        super().__init__()
        self.M('M2', 'vbiasp', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='180n', w='720n')
        self.M('M0', 'net010', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='250n', w='360n')
        self.M('M3', 'vbiasp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='130n', w='3.84u')
        self.M('M1', 'vbiasn', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='360n', w='1.44u')
        self.R('R0', 'vbiasn', 'net010', '15k')

class subckt_lg_pmos(SubCircuitFactory):
    __name__ = 'lg_pmos'
    __nodes__ = ('biasn', 'vbiasp')
    def __init__(self):
        super().__init__()
        self.M('M10', 'vbiasp', 'biasn', 'gnd!', 'gnd!', 'nmos', l='500n', w='3.84u')
        self.M('M3', 'vbiasp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='500n', w='960n')

class subckt_single_ended_low_voltage_cascode_pmos(SubCircuitFactory):
    __name__ = 'single_ended_low_voltage_cascode_pmos'
    __nodes__ = ('vbiasp', 'vinn', 'vinp', 'voutp')
    def __init__(self):
        super().__init__()
        self.M('M7', 'voutp', 'vinn', 'net11', 'net18', 'pmos', l='720n', w='7.68u')
        self.M('M6', 'net13', 'vinp', 'net11', 'net18', 'pmos', l='360n', w='5.76u')
        self.M('M5', 'net11', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='500n', w='3.84u')
        self.M('M1', 'voutp', 'net17', 'net20', 'gnd!', 'nmos', l='180n', w='2.88u')
        self.M('M0', 'net13', 'net17', 'net19', 'gnd!', 'nmos', l='360n', w='3.84u')
        self.M('M9', 'net20', 'net13', 'gnd!', 'gnd!', 'nmos', l='250n', w='7.68u')
        self.M('M8', 'net19', 'net13', 'gnd!', 'gnd!', 'nmos', l='500n', w='1.44u')

circuit.subcircuit(subckt_cr14_2())
circuit.subcircuit(subckt_lg_pmos())
circuit.subcircuit(subckt_single_ended_low_voltage_cascode_pmos())

circuit.X('IOTA', 'single_ended_low_voltage_cascode_pmos', 'lg_vbiasp', 'vinn', 'vinp', 'voutp')
circuit.X('ILG_PMOS', 'lg_pmos', 'biasn', 'lg_vbiasp')
circuit.X('IBCR14_2', 'cr14_2', 'biasn', 'vbiasp')

