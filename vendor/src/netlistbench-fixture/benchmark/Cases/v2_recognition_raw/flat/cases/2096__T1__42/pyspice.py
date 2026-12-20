from PySpice.Spice.Netlist import Circuit

circuit = Circuit('2096')

circuit.M('0', 'vout1', 'net38', 'vss', 'vss', 'nmos', l='500n', w='7.68u')
circuit.M('1', 'net38', 'net35', 'vss', 'vss', 'nmos', l='250n', w='1.92u')
circuit.M('2', 'net35', 'net35', 'vss', 'vss', 'nmos', l='500n', w='1.92u')
circuit.M('3', 'vout1', 'net1004', 'vdd', 'vdd', 'pmos', l='130n', w='720n')
circuit.M('4', 'net33', 'net1004', 'vdd', 'vdd', 'pmos', l='250n', w='960n')
circuit.M('5', 'net38', 'vin2', 'net33', 'net39', 'pmos', l='720n', w='2.88u')
circuit.M('6', 'net35', 'vin1', 'net33', 'net39', 'pmos', l='360n', w='960n')
circuit.C('0', 'vout1', 'net38', '200f')
circuit.M('7', 'net1004', 'net1007', 'vss', 'vss', 'nmos', l='720n', w='2.88u')
circuit.M('8', 'net1004', 'net1004', 'vdd', 'vdd', 'pmos', l='360n', w='360n')
circuit.R('0', 'net1007', 'vss', '39k')
circuit.M('9', 'vb1', 'net12', 'net1007', 'vss', 'nmos', l='1u', w='720n')
circuit.M('10', 'net12', 'net1007', 'vss', 'vss', 'nmos', l='250n', w='2.88u')
circuit.M('11', 'vb1', 'vb1', 'vdd', 'vdd', 'pmos', l='720n', w='7.68u')
circuit.M('12', 'net12', 'vb1', 'vdd', 'vdd', 'pmos', l='500n', w='3.84u')

