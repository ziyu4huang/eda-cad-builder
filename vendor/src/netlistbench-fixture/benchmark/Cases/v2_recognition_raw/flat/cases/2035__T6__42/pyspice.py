from PySpice.Spice.Netlist import Circuit

circuit = Circuit('2035')

circuit.M('0', 'vout1', 'net1005', 'vss', 'vss', 'nmos', l='250n', w='1.92u')
circuit.M('1', 'net011', 'vin1', 'net16', 'vss', 'nmos', l='1u', w='480n')
circuit.M('2', 'net07', 'vin2', 'net16', 'vss', 'nmos', l='250n', w='360n')
circuit.M('3', 'net16', 'net1005', 'vss', 'vss', 'nmos', l='360n', w='360n')
circuit.M('4', 'net011', 'net07', 'vdd', 'vdd', 'pmos', l='500n', w='2.88u')
circuit.M('5', 'net07', 'net07', 'vdd', 'vdd', 'pmos', l='1u', w='480n')
circuit.M('6', 'vout1', 'net011', 'vdd', 'vdd', 'pmos', l='1u', w='1.92u')
circuit.C('0', 'vout1', 'net011', '200f')
circuit.M('7', 'net1005', 'net1005', 'vss', 'vss', 'nmos', l='180n', w='3.84u')
circuit.M('8', 'net1005', 'net1006', 'vdd', 'vdd', 'pmos', l='180n', w='5.76u')
circuit.M('9', 'net1006', 'net1006', 'vdd', 'vdd', 'pmos', l='720n', w='360n')
circuit.M('10', 'vb1', 'net1006', 'vdd', 'vdd', 'pmos', l='720n', w='3.84u')
circuit.R('0', 'net15', 'vss', '2.2k')
circuit.M('11', 'vb1', 'vb1', 'vss', 'vss', 'nmos', l='720n', w='960n')
circuit.M('12', 'net1006', 'vb1', 'net15', 'vss', 'nmos', l='250n', w='2.88u')

