from PySpice.Spice.Netlist import Circuit

circuit = Circuit('1786')

circuit.M('0', 'net27', 'net12', 'vss', 'vss', 'nmos', l='130n', w='7.68u')
circuit.M('1', 'net21', 'net12', 'vss', 'vss', 'nmos', l='130n', w='5.76u')
circuit.M('2', 'net12', 'net1003', 'net27', 'vss', 'nmos', l='1u', w='5.76u')
circuit.M('3', 'vout1', 'net1003', 'net21', 'vss', 'nmos', l='360n', w='5.76u')
circuit.M('4', 'net32', 'vin1', 'net10', 'vss', 'nmos', l='500n', w='2.88u')
circuit.M('5', 'net26', 'vin2', 'net10', 'vss', 'nmos', l='360n', w='5.76u')
circuit.M('6', 'net10', 'net1001', 'vss', 'vss', 'nmos', l='1u', w='5.76u')
circuit.M('7', 'net12', 'vb2', 'net26', 'vdd', 'pmos', l='500n', w='2.88u')
circuit.M('8', 'vout1', 'vb2', 'net32', 'vdd', 'pmos', l='1u', w='1.44u')
circuit.M('9', 'net32', 'vb1', 'vdd', 'vdd', 'pmos', l='250n', w='2.88u')
circuit.M('10', 'net26', 'vb1', 'vdd', 'vdd', 'pmos', l='1u', w='7.68u')
circuit.M('11', 'net1003', 'net1003', 'net1001', 'vss', 'nmos', l='720n', w='2.88u')
circuit.M('12', 'net1001', 'net1001', 'vss', 'vss', 'nmos', l='720n', w='7.68u')
circuit.M('13', 'net1003', 'net1006', 'vdd', 'vdd', 'pmos', l='500n', w='3.84u')
circuit.R('0', 'vdd', 'net6', '1.5k')
circuit.R('1', 'net1006', 'vss', '1.2k')
circuit.M('14', 'net1006', 'net1006', 'net6', 'vdd', 'pmos', l='130n', w='360n')

