from PySpice.Spice.Netlist import Circuit
from PySpice.Spice.Netlist import SubCircuitFactory

circuit = Circuit('align_single_ended_low_voltage_cascode_pmos_LG_npmos_cr2_2')

class subckt_cr2_2_wilson(SubCircuitFactory):
    __name__ = 'cr2_2_wilson'
    __nodes__ = ('vbiasn', 'vbiasp')
    def __init__(self):
        super().__init__()
        self.R('R0', 'vbiasn', 'gnd!', '12k')
        self.M('M2', 'vbiasp', 'net12', 'vbiasn', 'gnd!', 'nmos', l='180n', w='1.44u')
        self.M('M0', 'net12', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='500n', w='5.76u')
        self.M('M3', 'vbiasp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='130n', w='360n')
        self.M('M1', 'net12', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='130n', w='7.68u')

class subckt_lg_npmos(SubCircuitFactory):
    __name__ = 'lg_npmos'
    __nodes__ = ('biasn', 'vbiasn', 'vbiasp')
    def __init__(self):
        super().__init__()
        self.M('M4', 'vbiasp', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='250n', w='3.84u')
        self.M('M2', 'vbiasn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='1u', w='1.44u')
        self.M('M10', 'neta', 'biasn', 'gnd!', 'gnd!', 'nmos', l='130n', w='5.76u')
        self.M('M3', 'vbiasp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='360n', w='7.68u')
        self.M('M1', 'vbiasn', 'neta', 'vdd!', 'vdd!', 'pmos', l='1u', w='7.68u')
        self.M('M0', 'neta', 'neta', 'vdd!', 'vdd!', 'pmos', l='720n', w='480n')

class subckt_single_ended_low_voltage_cascode_pmos(SubCircuitFactory):
    __name__ = 'single_ended_low_voltage_cascode_pmos'
    __nodes__ = ('vbiasp', 'vinn', 'vinp', 'voutp')
    def __init__(self):
        super().__init__()
        self.M('M7', 'voutp', 'vinn', 'net11', 'net18', 'pmos', l='360n', w='480n')
        self.M('M6', 'net13', 'vinp', 'net11', 'net18', 'pmos', l='720n', w='1.44u')
        self.M('M5', 'net11', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='500n', w='960n')
        self.M('M1', 'voutp', 'net17', 'net20', 'gnd!', 'nmos', l='250n', w='360n')
        self.M('M0', 'net13', 'net17', 'net19', 'gnd!', 'nmos', l='360n', w='5.76u')
        self.M('M9', 'net20', 'net13', 'gnd!', 'gnd!', 'nmos', l='250n', w='5.76u')
        self.M('M8', 'net19', 'net13', 'gnd!', 'gnd!', 'nmos', l='130n', w='1.44u')

circuit.subcircuit(subckt_cr2_2_wilson())
circuit.subcircuit(subckt_lg_npmos())
circuit.subcircuit(subckt_single_ended_low_voltage_cascode_pmos())

circuit.X('IOTA', 'single_ended_low_voltage_cascode_pmos', 'lg_vbiasp', 'vinn', 'vinp', 'voutp')
circuit.X('ILG_NPMOS', 'lg_npmos', 'biasn', 'lg_vbiasn', 'lg_vbiasp')
circuit.X('IBCR2_2_WILSON', 'cr2_2_wilson', 'biasn', 'vbiasp')

