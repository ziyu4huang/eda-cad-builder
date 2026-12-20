from PySpice.Spice.Netlist import Circuit
from PySpice.Spice.Netlist import SubCircuitFactory

circuit = Circuit('align_single_ended_telescopic_LG_load_biasp_cr9_1')

class subckt_cr9_1(SubCircuitFactory):
    __name__ = 'cr9_1'
    __nodes__ = ('vbiasn',)
    def __init__(self):
        super().__init__()
        self.R('R1', 'net05', 'gnd!', '820')
        self.R('RF', 'vdd!', 'vbiasn', '2.7k')
        self.M('M0', 'vbiasn', 'vbiasn', 'net05', 'gnd!', 'nmos', l='360n', w='720n')

class subckt_lg_load_biasp(SubCircuitFactory):
    __name__ = 'lg_load_biasp'
    __nodes__ = ('biasn', 'vbiasp1', 'vbiasp2')
    def __init__(self):
        super().__init__()
        self.M('M0', 'vbiasp2', 'biasn', 'gnd!', 'gnd!', 'nmos', l='180n', w='2.88u')
        self.M('M1', 'vbiasp2', 'vbiasp2', 'vbiasp1', 'vdd!', 'pmos', l='360n', w='7.68u')
        self.M('M3', 'vbiasp1', 'vbiasp1', 'vdd!', 'vdd!', 'pmos', l='250n', w='360n')

class subckt_single_ended_telescopic(SubCircuitFactory):
    __name__ = 'single_ended_telescopic'
    __nodes__ = ('vbiasn', 'vbiasp2', 'vinn', 'vinp', 'voutp')
    def __init__(self):
        super().__init__()
        self.M('M3', 'voutp', 'vinp', 'net11', 'gnd!', 'nmos', l='360n', w='720n')
        self.M('M0', 'net13', 'vinn', 'net11', 'gnd!', 'nmos', l='500n', w='960n')
        self.M('M4', 'net11', 'vbiasn', 'gnd!', 'gnd!', 'nmos', l='180n', w='1.44u')
        self.M('M6', 'net13', 'vbiasp2', 'net016', 'vdd!', 'pmos', l='360n', w='3.84u')
        self.M('M5', 'voutp', 'vbiasp2', 'net014', 'vdd!', 'pmos', l='720n', w='480n')
        self.M('M1', 'net014', 'net13', 'vdd!', 'vdd!', 'pmos', l='720n', w='3.84u')
        self.M('M2', 'net016', 'net13', 'vdd!', 'vdd!', 'pmos', l='1u', w='960n')

circuit.subcircuit(subckt_cr9_1())
circuit.subcircuit(subckt_lg_load_biasp())
circuit.subcircuit(subckt_single_ended_telescopic())

circuit.X('IOTA', 'single_ended_telescopic', 'lg_vbiasn', 'lg_vbiasp2', 'vinn', 'vinp', 'voutp')
circuit.X('ILG_LOAD_BIASP', 'lg_load_biasp', 'biasn', 'lg_vbiasp1', 'lg_vbiasp2')
circuit.X('IBCR9_1', 'cr9_1', 'biasn')

