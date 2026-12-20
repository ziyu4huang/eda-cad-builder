from PySpice.Spice.Netlist import Circuit

circuit = Circuit('1794')

circuit.M('0', 'net27', 'net12', 'vss', 'vss', 'nmos', l='1u', w='960n')
circuit.M('1', 'net21', 'net12', 'vss', 'vss', 'nmos', l='180n', w='7.68u')
circuit.M('2', 'net12', 'net1003', 'net27', 'vss', 'nmos', l='720n', w='1.92u')
circuit.M('3', 'vout1', 'net1003', 'net21', 'vss', 'nmos', l='130n', w='3.84u')
circuit.M('4', 'net32', 'vin1', 'net10', 'vss', 'nmos', l='720n', w='2.88u')
circuit.M('5', 'net26', 'vin2', 'net10', 'vss', 'nmos', l='720n', w='960n')
circuit.M('6', 'net10', 'vb2', 'vss', 'vss', 'nmos', l='720n', w='7.68u')
circuit.M('7', 'net12', 'vb3', 'net26', 'vdd', 'pmos', l='500n', w='2.88u')
circuit.M('8', 'vout1', 'vb3', 'net32', 'vdd', 'pmos', l='720n', w='2.88u')
circuit.M('9', 'net32', 'vb1', 'vdd', 'vdd', 'pmos', l='360n', w='1.44u')
circuit.M('10', 'net26', 'vb1', 'vdd', 'vdd', 'pmos', l='180n', w='3.84u')
circuit.M('11', 'net9', 'net1003', 'vss', 'vss', 'nmos', l='720n', w='7.68u')
circuit.M('12', 'net1003', 'net1003', 'net9', 'vss', 'nmos', l='250n', w='360n')
circuit.M('13', 'net1003', 'net1006', 'vdd', 'vdd', 'pmos', l='720n', w='720n')
circuit.M('14', 'net1006', 'net1006', 'vdd', 'vdd', 'pmos', l='180n', w='360n')
circuit.M('15', 'vb4', 'net1006', 'vdd', 'vdd', 'pmos', l='130n', w='480n')
circuit.R('0', 'net15', 'vss', '18k')
circuit.M('16', 'vb4', 'vb4', 'vss', 'vss', 'nmos', l='360n', w='3.84u')
circuit.M('17', 'net1006', 'vb4', 'net15', 'vss', 'nmos', l='720n', w='720n')

