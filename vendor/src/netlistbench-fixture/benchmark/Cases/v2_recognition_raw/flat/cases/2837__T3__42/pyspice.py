from PySpice.Spice.Netlist import Circuit

circuit = Circuit('2837')

circuit.M('0', 'vout1', 'vss', 'net13', 'vss', 'nmos', l='250n', w='360n')
circuit.M('1', 'net11', 'net12', 'net13', 'vss', 'nmos', l='720n', w='480n')
circuit.M('2', 'net13', 'net1005', 'vss', 'vss', 'nmos', l='500n', w='360n')
circuit.M('3', 'net11', 'net18', 'net19', 'vdd', 'pmos', l='180n', w='1.92u')
circuit.M('4', 'vout1', 'net18', 'net20', 'vdd', 'pmos', l='130n', w='7.68u')
circuit.M('5', 'net20', 'net11', 'vdd', 'vdd', 'pmos', l='360n', w='3.84u')
circuit.M('6', 'net19', 'net11', 'vdd', 'vdd', 'pmos', l='180n', w='960n')
circuit.M('7', 'net1005', 'net1005', 'vss', 'vss', 'nmos', l='180n', w='7.68u')
circuit.M('8', 'net1005', 'net1006', 'vdd', 'vdd', 'pmos', l='250n', w='5.76u')
circuit.M('9', 'net1006', 'net1006', 'vdd', 'vdd', 'pmos', l='360n', w='2.88u')
circuit.M('10', 'vb1', 'net1006', 'vdd', 'vdd', 'pmos', l='180n', w='1.44u')
circuit.R('0', 'net15', 'vss', '3.3k')
circuit.M('11', 'vb1', 'vb1', 'vss', 'vss', 'nmos', l='250n', w='5.76u')
circuit.M('12', 'net1006', 'vb1', 'net15', 'vss', 'nmos', l='500n', w='7.68u')
circuit.M('13', 'vin1', 'vclk1', 'net11', 'vss', 'nmos', l='130n', w='2.88u')
circuit.M('14', 'net11', 'vclk2', 'net12', 'vss', 'nmos', l='250n', w='1.44u')
circuit.C('0', 'net12', 'vout1', '2p')
circuit.C('1', 'net11', 'vss', '5p')

