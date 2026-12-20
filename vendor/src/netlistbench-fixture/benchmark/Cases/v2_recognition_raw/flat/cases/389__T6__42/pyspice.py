from PySpice.Spice.Netlist import Circuit

circuit = Circuit('389')

circuit.M('2', 'vin2', 'vclk1', 'vout2', 'vss', 'nmos', l='1u', w='1.44u')
circuit.M('1', 'vin1', 'vclk1', 'vout1', 'vss', 'nmos', l='720n', w='360n')
circuit.C('1', 'vout2', 'vss', '10f')
circuit.C('0', 'vout1', 'vss', '10f')

