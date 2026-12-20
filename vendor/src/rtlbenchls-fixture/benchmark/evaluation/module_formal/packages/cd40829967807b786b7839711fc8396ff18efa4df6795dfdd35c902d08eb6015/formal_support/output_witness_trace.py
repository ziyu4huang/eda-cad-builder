"""Portable initialized-output witness mapping and original SAT confirmation."""
from pathlib import Path
import hashlib,json
from miter_scope import initial_values,require

def sha(path):return hashlib.sha256(Path(path).read_bytes()).hexdigest()

def vcd_frames(path):
    scope, variables, frames, current = [], {}, [], None
    header = True
    for raw in Path(path).read_text().splitlines():
        line = raw.strip()
        if header:
            tokens = line.split()
            if line.startswith('$scope '):
                scope.append(tokens[2].lstrip('\\'))
            elif line.startswith('$upscope '):
                scope.pop()
            elif line.startswith('$var '):
                variables[tokens[3]] = (tuple(scope + [tokens[4].lstrip('\\')]), int(tokens[2]))
            elif line == '$enddefinitions $end':
                header = False
            continue
        if not line.startswith('b'):
            continue
        value, identity = line[1:].split()
        if identity == 't':
            require(set(value) <= {'0', '1'}, 'Undefined SMT frame index')
            if current is not None and current['signals']:
                frames.append(current)
            current = {'smt_step': int(value, 2), 'signals': {}}
            continue
        if current is None or identity not in variables:
            continue
        name, width = variables[identity]
        if len(name) == 2 and name[0] == 'event_contract':
            require(len(value) == width and set(value) <= {'0', '1'}, 'Concrete complete defined root trace values required')
            current['signals'][name[1]] = value
    if current is not None and current['signals']:
        frames.append(current)
    require(frames and [f['smt_step'] for f in frames] == list(range(len(frames))), 'Initialized SMT trace must start at zero with contiguous event steps')
    return frames

def waves(document):
    result={}
    for signal in document['signal']:
        name=signal['name'].lstrip('\\')
        require(name not in result,'Duplicate original SAT witness signal')
        data=iter(signal.get('data',[]));values=[];previous=None
        for token in signal['wave']:
            if token=='.':
                values.append(previous);continue
            datum=next(data,None)if 'data'in signal else None
            if token=='=':
                require(datum is not None and datum and set(datum)<={'0','1'},'Concrete original SAT vector value required')
                previous=datum
            elif token in ('0','1'):
                previous=token
            elif token=='4':
                previous=None
            else:
                raise ValueError('Undefined or unsupported original SAT witness token')
            values.append(previous)
        result[name]=values
    return result


def validate_initial(model,initial_state,source_pairs):
    known=initial_values(model);values={}
    for name in('gold_state','gate_state','gold_all_state','gate_all_state','started'):
        bits=model['netnames'][name]['bits'];value=initial_state[name]
        require(len(bits)==len(value)and set(value)<={'0','1'},'Complete defined original state/init witness required')
        for bit,digit in zip(bits,reversed(value)):
            require(known.get(bit)is None or known[bit]==digit,'Original known source/history initial value differs')
            require(bit not in values or values[bit]==digit,'Source/history state witness aliases disagree')
            values[bit]=digit
    require(initial_state['started']=='0','Original startup marker must remain zero')
    gold,gate=initial_state['gold_state'][::-1],initial_state['gate_state'][::-1]
    require(all(gold[a]==gate[b]for a,b in source_pairs),'Full original arbitrary source initial pairing differs')
    for side in('gold','gate'):
        require(model['netnames'][side+'_all_state']['bits']==model['netnames']['dut_'+side+'.event_all_state']['bits'],
                'Canonical complete source/history state target differs')


def map_candidate(model,source_pairs,vcd):
    frames=vcd_frames(vcd);require(0<len(frames)<=3,'Only the bounded initialized three-event scout is supported')
    primary={n:len(p['bits'])for n,p in model['ports'].items()if p['direction']=='input'}
    required=set(primary)|{'gold_state','gate_state','gold_all_state','gate_all_state','started','outputs_equal','initial_relation'}
    for frame in frames:
        require(required<=frame['signals'].keys(),'Actual solver trace omits complete source/init/input/output data')
        require(all(len(frame['signals'][n])==w and set(frame['signals'][n])<={'0','1'}for n,w in primary.items()),'Original complete defined primary input domain changed')
    initial={n:frames[0]['signals'][n]for n in('gold_state','gate_state','gold_all_state','gate_all_state','started')}
    validate_initial(model,initial,source_pairs)
    require(frames[0]['signals']['initial_relation']=='1'and all(f['signals']['started']=='1'for f in frames[1:]),'Original startup/source correspondence differs')
    failure=next((f['smt_step']for f in frames if f['signals']['outputs_equal']=='0'),None)
    require(failure is not None,'State-only mismatch is not an observable output counterexample')
    return {'source_pairs':source_pairs,'initial_state':initial,'input_prefix':[{n:f['signals'][n]for n in sorted(primary)}for f in frames],
            'failure_smt_step':failure,'failure_original_SAT_step':failure+1,'original_SAT_steps':3,
            'independent_original_SAT_replay_required':True}


SAT_SETUP='\n'.join(['read_json exposed.json','read_verilog -formal -sv contract.sv','hierarchy -check -top event_contract',
    'proc -noopt; flatten; opt_expr -keepdc; opt_clean; chformal -lower; check -assert',''])


def sat_script(model,candidate):
    validate_initial(model,candidate['initial_state'],candidate['source_pairs'])
    primary={n:len(p['bits'])for n,p in model['ports'].items()if p['direction']=='input'}
    frames=candidate['input_prefix'];require(0<len(frames)<=3,'Complete original initialized input prefix required')
    require(0<=candidate['failure_smt_step']<len(frames)and candidate['failure_original_SAT_step']==candidate['failure_smt_step']+1,'Original output witness frame mapping differs')
    text='sat -seq 3 -set-assumes -set-def-inputs -set-init-def -prove outputs_equal 1 -verify -show-ports -dump_json original_output_witness.json'
    for side in('gold','gate'):
        value=candidate['initial_state'][side+'_all_state'];text+=f" -set-at 1 dut_{side}.event_all_state {len(value)}'b{value}"
    for i,frame in enumerate(frames,1):
        require(set(frame)==set(primary)and all(len(frame[n])==w and set(frame[n])<={'0','1'}for n,w in primary.items()),'Every original input must be concrete at each mapped event frame')
        for name,value in sorted(frame.items()):text+=f" -set-at {i} {name} {len(value)}'b{value}"
    text+=f" -set-at {candidate['failure_original_SAT_step']} outputs_equal 0"
    for name in('gold_state','gate_state','gold_all_state','gate_all_state','started'):text+=' -show '+name
    return SAT_SETUP+text+'\n'


def confirm_sat(model,candidate,work,code):
    work=Path(work);require(code==1 and'SAT proof finished - model found: FAIL!'in(work/'sat.log').read_text(),
        'Independent initialized original four-state SAT did not confirm an actual output counterexample')
    require((work/'replay.ys').read_text()==sat_script(model,candidate),'Original miter SAT witness query changed')
    witness=waves(json.loads((work/'original_output_witness.json').read_text()))
    index=candidate['failure_original_SAT_step']
    require(witness['outputs_equal'][index]=='0'and witness['reference_defined'][index]=='1'and witness['initial_relation'][1]=='1',
        'Original SAT witness must show a defined reference output mismatch in the full initialized domain')
    for name,value in candidate['initial_state'].items():require(witness[name][1]==value,'Original SAT initial state or first-frame alignment differs')
    for i,frame in enumerate(candidate['input_prefix'],1):
        for name,value in frame.items():require(witness[name][i]==value,'Original SAT actual input/frame mapping differs')
    return {'original_initialized_output_counterexample_confirmed':True,'independent_original_four_state_SAT':True,
            'original_SAT_step':index,'witness_sha256':sha(work/'original_output_witness.json'),'solver_log_sha256':sha(work/'sat.log')}
