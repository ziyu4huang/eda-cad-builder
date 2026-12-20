from PySpice.Spice.Netlist import Circuit

circuit = Circuit('2785')

circuit.M('0', 'vout1', 'vss', 'net16', 'vss', 'nmos', l='1u', w='480n')
circuit.M('1', 'vb1', 'net12', 'net16', 'vss', 'nmos', l='180n', w='2.88u')
circuit.M('2', 'net16', 'net1005', 'vss', 'vss', 'nmos', l='130n', w='960n')
circuit.M('3', 'vout1', 'vb1', 'vdd', 'vdd', 'pmos', l='130n', w='7.68u')
circuit.M('4', 'vb1', 'vb1', 'vdd', 'vdd', 'pmos', l='130n', w='3.84u')
circuit.M('5', 'net1005', 'net1005', 'vss', 'vss', 'nmos', l='130n', w='960n')
circuit.M('6', 'net1005', 'net1006', 'vdd', 'vdd', 'pmos', l='130n', w='720n')
circuit.R('0', 'net1006', 'vss', '220')
circuit.M('7', 'net1006', 'net1006', 'vdd', 'vdd', 'pmos', l='180n', w='360n')
circuit.M('8', 'vin1', 'vclk1', 'net11', 'vss', 'nmos', l='130n', w='7.68u')
circuit.M('9', 'net11', 'vclk2', 'net12', 'vss', 'nmos', l='250n', w='960n')
circuit.C('0', 'net12', 'vout1', '10f')
circuit.C('1', 'net11', 'vss', '10p')

