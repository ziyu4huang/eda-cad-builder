from PySpice.Spice.Netlist import Circuit
from PySpice.Spice.Netlist import SubCircuitFactory

circuit = Circuit('align_single_ended_low_voltage_cascode_pmos_LG_pmos_cr3_2')

class subckt_cr3_2(SubCircuitFactory):
    __name__ = 'cr3_2'
    __nodes__ = ('vbiasn', 'vbiasp')
    def __init__(self):
        super().__init__()
        self.M('M3', 'vbiasp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='180n', w='2.88u')
        self.M('M1', 'vbiasn', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='130n', w='360n')
        self.R('R0', 'net15', 'gnd!', '33k')
        self.M('M0', 'vbiasn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='250n', w='960n')
        self.M('M2', 'vbiasp', 'vbiasn', 'net15', 'gnd!', 'nmos', l='130n', w='2.88u')

class subckt_lg_pmos(SubCircuitFactory):
    __name__ = 'lg_pmos'
    __nodes__ = ('biasn', 'vbiasp')
    def __init__(self):
        super().__init__()
        self.M('M10', 'vbiasp', 'biasn', 'gnd!', 'gnd!', 'nmos', l='500n', w='960n')
        self.M('M3', 'vbiasp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='1u', w='7.68u')

class subckt_single_ended_low_voltage_cascode_pmos(SubCircuitFactory):
    __name__ = 'single_ended_low_voltage_cascode_pmos'
    __nodes__ = ('vbiasp', 'vinn', 'vinp', 'voutp')
    def __init__(self):
        super().__init__()
        self.M('M7', 'voutp', 'vinn', 'net11', 'net18', 'pmos', l='250n', w='1.44u')
        self.M('M6', 'net13', 'vinp', 'net11', 'net18', 'pmos', l='130n', w='5.76u')
        self.M('M5', 'net11', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='250n', w='1.92u')
        self.M('M1', 'voutp', 'net17', 'net20', 'gnd!', 'nmos', l='720n', w='1.44u')
        self.M('M0', 'net13', 'net17', 'net19', 'gnd!', 'nmos', l='720n', w='360n')
        self.M('M9', 'net20', 'net13', 'gnd!', 'gnd!', 'nmos', l='250n', w='1.44u')
        self.M('M8', 'net19', 'net13', 'gnd!', 'gnd!', 'nmos', l='180n', w='5.76u')

circuit.subcircuit(subckt_cr3_2())
circuit.subcircuit(subckt_lg_pmos())
circuit.subcircuit(subckt_single_ended_low_voltage_cascode_pmos())

circuit.X('IOTA', 'single_ended_low_voltage_cascode_pmos', 'lg_vbiasp', 'vinn', 'vinp', 'voutp')
circuit.X('ILG_PMOS', 'lg_pmos', 'biasn', 'lg_vbiasp')
circuit.X('IBCR3_2', 'cr3_2', 'biasn', 'vbiasp')

