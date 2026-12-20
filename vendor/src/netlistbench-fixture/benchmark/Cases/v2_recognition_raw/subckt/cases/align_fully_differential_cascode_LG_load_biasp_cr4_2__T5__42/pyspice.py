from PySpice.Spice.Netlist import Circuit
from PySpice.Spice.Netlist import SubCircuitFactory

circuit = Circuit('align_fully_differential_cascode_LG_load_biasp_cr4_2')

class subckt_cr4_2(SubCircuitFactory):
    __name__ = 'cr4_2'
    __nodes__ = ('vbiasn', 'vbiasp')
    def __init__(self):
        super().__init__()
        self.M('M11', 'net023', 'net024', 'vbiasn', 'gnd!', 'nmos', l='1u', w='2.88u')
        self.M('M8', 'net025', 'net010', 'net023', 'gnd!', 'nmos', l='130n', w='2.88u')
        self.M('M9', 'net024', 'net024', 'net023', 'gnd!', 'nmos', l='500n', w='5.76u')
        self.M('M7', 'net010', 'net010', 'net025', 'gnd!', 'nmos', l='360n', w='2.88u')
        self.M('M2', 'vbiasn', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='360n', w='360n')
        self.M('M0', 'vbiasp', 'net025', 'gnd!', 'gnd!', 'nmos', l='250n', w='3.84u')
        self.M('M10', 'net024', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='1u', w='2.88u')
        self.M('M4', 'net010', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='500n', w='1.44u')
        self.M('M3', 'vbiasn', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='1u', w='720n')
        self.M('M1', 'vbiasp', 'vbiasp', 'vdd!', 'vdd!', 'pmos', l='1u', w='5.76u')

class subckt_fully_differential_cascode(SubCircuitFactory):
    __name__ = 'fully_differential_cascode'
    __nodes__ = ('vbiasn', 'vbiasp1', 'vbiasp2', 'vinn', 'vinp', 'voutn', 'voutp')
    def __init__(self):
        super().__init__()
        self.M('M3', 'voutn', 'vinp', 'net16', 'gnd!', 'nmos', l='360n', w='5.76u')
        self.M('M0', 'voutp', 'vinn', 'net16', 'gnd!', 'nmos', l='130n', w='720n')
        self.M('M4', 'net16', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='720n', w='480n')
        self.M('M6', 'voutp', 'vbiasp2', 'net22', 'vdd!', 'pmos', l='1u', w='480n')
        self.M('M5', 'voutn', 'vbiasp2', 'net21', 'vdd!', 'pmos', l='180n', w='720n')
        self.M('M1', 'net21', 'vbiasp1', 'vdd!', 'vdd!', 'pmos', l='130n', w='7.68u')
        self.M('M2', 'net22', 'vbiasp1', 'vdd!', 'vdd!', 'pmos', l='250n', w='5.76u')

class subckt_lg_load_biasp(SubCircuitFactory):
    __name__ = 'lg_load_biasp'
    __nodes__ = ('biasn', 'vbiasp1', 'vbiasp2')
    def __init__(self):
        super().__init__()
        self.M('M0', 'vbiasp2', 'biasn', 'gnd!', 'gnd!', 'nmos', l='1u', w='1.92u')
        self.M('M1', 'vbiasp2', 'vbiasp2', 'vbiasp1', 'vdd!', 'pmos', l='360n', w='480n')
        self.M('M3', 'vbiasp1', 'vbiasp1', 'vdd!', 'vdd!', 'pmos', l='1u', w='1.44u')

circuit.subcircuit(subckt_cr4_2())
circuit.subcircuit(subckt_fully_differential_cascode())
circuit.subcircuit(subckt_lg_load_biasp())

circuit.X('IOTA', 'fully_differential_cascode', 'lg_vbiasn', 'lg_vbiasp1', 'lg_vbiasp2', 'vinn', 'vinp', 'voutn', 'voutp')
circuit.X('ILG_LOAD_BIASP', 'lg_load_biasp', 'biasn', 'lg_vbiasp1', 'lg_vbiasp2')
circuit.X('IBCR4_2', 'cr4_2', 'biasn', 'vbiasp')

