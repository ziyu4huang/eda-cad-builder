"""Require the explicit reviewed contract for this private compiler variant."""

CONTRACT = {
    'schema': 'rtl_benchls.known_event_history_aliases.v1',
    'target': 'compiled_global_event_registers',
    'merge_rule': 'identical_complete_D_vectors_and_identical_fully_defined_initial_values',
    'unknown_startup_storage': 'unchanged',
    'source_rtl_and_payload': 'unchanged',
    'required_raw_proofs': ['initial_domain_nonempty', 'startup_alias_and_state_defined',
                            'unbounded_alias_and_state_defined_induction'],
    'complete_source_theorem': 'unchanged',
    'reset_assumptions': [],
    'clock_constraints': [],
}


def validate(package):
    if (package.get('known_history_alias_contract') != CONTRACT
            or package.get('proof_mode') != 'complete_event_transition_sec'
            or package.get('task_id') not in ('1.1', '1.3', '2.1')
            or package.get('event_contract', {}).get('profile') != 'complete_event_transition_sec_v1'
            or package['event_contract'].get('reset_assumptions') != []
            or package['event_contract'].get('clock_constraints') != []
            or any(name in package for name in (
                'source_context', 'project_repair_contract', 'project_completion_contract',
                'ansi_port_frontend_contract', 'declaration_frontend_contract',
                'constant_initialization_contract', 'declared_local_state_contract',
                'state_admission_profile'))):
        raise ValueError('Known-history normalization requires its exact standalone complete-event contract')


# Preserve the complete original validator for every pre-existing task.
_validate_parent = validate

import json

DEBUG_CASES = json.loads(r'''
{
  "t3.1.review.0272b38a9b602a7291040681": {
    "task_id": "3.1",
    "case_id": "t3.1.review.0272b38a9b602a7291040681",
    "browser_id": "3.1-00025",
    "payload_manifest": "benchmark/module-level/debugging/direct/task-3.1/payloads/3.1-00025.json",
    "payload_sha256": "a6884b917331a6ea1fd7ed42e8e9469f26e840545c0200c11aac722f9d7e2fef",
    "source_binding": {
      "source_asset": "benchmark/assets/8c38c63c02c2fae91b80b00e7a0d5c7d5133fdb06d25c8b60ed98c708d749ab4.txt",
      "source_sha256": "8c38c63c02c2fae91b80b00e7a0d5c7d5133fdb06d25c8b60ed98c708d749ab4",
      "preprocessed_sha256": "f5a7831ab82578453497e19305fdffa2c97aff0f9476653ad5c72bd4306c8189",
      "defines": [],
      "parameters": "retained defaults",
      "buggy_asset": "benchmark/assets/a81b9291a6a61e95446b01592466e0201b186f6ce3973fc778271f3e28d8a350.txt",
      "buggy_sha256": "a81b9291a6a61e95446b01592466e0201b186f6ce3973fc778271f3e28d8a350",
      "task_protocol": {
        "payload_sha256": "a6884b917331a6ea1fd7ed42e8e9469f26e840545c0200c11aac722f9d7e2fef",
        "task_sha256": "5bd865203095e97f81ab05ffd46f9bf5e278624787f76a89d204c0fb1cbc7f61",
        "specification_sha256": "ab73db096ec9ef9f585c7754a2ccd5198ce57c72d637812652e92243200d696a",
        "qualification_sha256": "3d301ff992912b7269413f77f524d8020e1a84ac02bafc212b90c00602c5d3f2"
      },
      "configuration_review": {
        "schema": "standalone_parameter_header_directives_v1",
        "golden": {
          "schema": "standalone_parameter_header_directives_v1",
          "top": "pcie_us_axil_master",
          "defines": [],
          "parameters": "retained defaults",
          "source_sha256": "8c38c63c02c2fae91b80b00e7a0d5c7d5133fdb06d25c8b60ed98c708d749ab4",
          "prepared_sha256": "f5a7831ab82578453497e19305fdffa2c97aff0f9476653ad5c72bd4306c8189",
          "directives": [
            "`resetall",
            "`timescale 1ns / 1ps",
            "`default_nettype none",
            "`resetall"
          ],
          "parameter_header": {
            "syntax_kind": "ParameterPortList",
            "hash_byte_offset": 1216,
            "sha256": "65fb44e183443103a330668e614aefe52e84f6b648299143ba6678abef173364"
          },
          "original_source_elaborated": true,
          "functional_macros_external_includes_and_nonheader_hashes_rejected": true
        },
        "buggy": {
          "schema": "standalone_parameter_header_directives_v1",
          "top": "pcie_us_axil_master",
          "defines": [],
          "parameters": "retained defaults",
          "source_sha256": "a81b9291a6a61e95446b01592466e0201b186f6ce3973fc778271f3e28d8a350",
          "prepared_sha256": "866abcc57c7254c414844e298b37716ea47a156d984d1d8ab2e6a57261b65578",
          "directives": [
            "`resetall",
            "`timescale 1ns / 1ps",
            "`default_nettype none",
            "`resetall"
          ],
          "parameter_header": {
            "syntax_kind": "ParameterPortList",
            "hash_byte_offset": 1216,
            "sha256": "65fb44e183443103a330668e614aefe52e84f6b648299143ba6678abef173364"
          },
          "original_source_elaborated": true,
          "functional_macros_external_includes_and_nonheader_hashes_rejected": true
        }
      }
    },
    "mutant_preprocessing": {
      "input_sha256": "a81b9291a6a61e95446b01592466e0201b186f6ce3973fc778271f3e28d8a350",
      "preprocessed_sha256": "866abcc57c7254c414844e298b37716ea47a156d984d1d8ab2e6a57261b65578",
      "preprocessor_version": "11.0.0",
      "defines": [],
      "ports": {
        "clk": {
          "direction": "input",
          "width": 1
        },
        "rst": {
          "direction": "input",
          "width": 1
        },
        "s_axis_cq_tdata": {
          "direction": "input",
          "width": 256
        },
        "s_axis_cq_tkeep": {
          "direction": "input",
          "width": 8
        },
        "s_axis_cq_tvalid": {
          "direction": "input",
          "width": 1
        },
        "s_axis_cq_tready": {
          "direction": "output",
          "width": 1
        },
        "s_axis_cq_tlast": {
          "direction": "input",
          "width": 1
        },
        "s_axis_cq_tuser": {
          "direction": "input",
          "width": 85
        },
        "m_axis_cc_tdata": {
          "direction": "output",
          "width": 256
        },
        "m_axis_cc_tkeep": {
          "direction": "output",
          "width": 8
        },
        "m_axis_cc_tvalid": {
          "direction": "output",
          "width": 1
        },
        "m_axis_cc_tready": {
          "direction": "input",
          "width": 1
        },
        "m_axis_cc_tlast": {
          "direction": "output",
          "width": 1
        },
        "m_axis_cc_tuser": {
          "direction": "output",
          "width": 33
        },
        "m_axil_awaddr": {
          "direction": "output",
          "width": 64
        },
        "m_axil_awprot": {
          "direction": "output",
          "width": 3
        },
        "m_axil_awvalid": {
          "direction": "output",
          "width": 1
        },
        "m_axil_awready": {
          "direction": "input",
          "width": 1
        },
        "m_axil_wdata": {
          "direction": "output",
          "width": 32
        },
        "m_axil_wstrb": {
          "direction": "output",
          "width": 4
        },
        "m_axil_wvalid": {
          "direction": "output",
          "width": 1
        },
        "m_axil_wready": {
          "direction": "input",
          "width": 1
        },
        "m_axil_bresp": {
          "direction": "input",
          "width": 2
        },
        "m_axil_bvalid": {
          "direction": "input",
          "width": 1
        },
        "m_axil_bready": {
          "direction": "output",
          "width": 1
        },
        "m_axil_araddr": {
          "direction": "output",
          "width": 64
        },
        "m_axil_arprot": {
          "direction": "output",
          "width": 3
        },
        "m_axil_arvalid": {
          "direction": "output",
          "width": 1
        },
        "m_axil_arready": {
          "direction": "input",
          "width": 1
        },
        "m_axil_rdata": {
          "direction": "input",
          "width": 32
        },
        "m_axil_rresp": {
          "direction": "input",
          "width": 2
        },
        "m_axil_rvalid": {
          "direction": "input",
          "width": 1
        },
        "m_axil_rready": {
          "direction": "output",
          "width": 1
        },
        "completer_id": {
          "direction": "input",
          "width": 16
        },
        "completer_id_enable": {
          "direction": "input",
          "width": 1
        },
        "status_error_cor": {
          "direction": "output",
          "width": 1
        },
        "status_error_uncor": {
          "direction": "output",
          "width": 1
        }
      }
    },
    "source_state_bits": 752,
    "source_known_initial_bits": 752
  },
  "t3.1.review.048a8d41b40a4f8cc95fe646": {
    "task_id": "3.1",
    "case_id": "t3.1.review.048a8d41b40a4f8cc95fe646",
    "browser_id": "3.1-00038",
    "payload_manifest": "benchmark/module-level/debugging/direct/task-3.1/payloads/3.1-00038.json",
    "payload_sha256": "da716d2eb232b0e6008146267af7309ebf16313428067f79d368d3658c96206c",
    "source_binding": {
      "source_asset": "benchmark/assets/8c38c63c02c2fae91b80b00e7a0d5c7d5133fdb06d25c8b60ed98c708d749ab4.txt",
      "source_sha256": "8c38c63c02c2fae91b80b00e7a0d5c7d5133fdb06d25c8b60ed98c708d749ab4",
      "preprocessed_sha256": "f5a7831ab82578453497e19305fdffa2c97aff0f9476653ad5c72bd4306c8189",
      "defines": [],
      "parameters": "retained defaults",
      "buggy_asset": "benchmark/assets/28cfd8e255d10455f71c026baa3d5d059536692870afe540193725f657c1b8ae.txt",
      "buggy_sha256": "28cfd8e255d10455f71c026baa3d5d059536692870afe540193725f657c1b8ae",
      "task_protocol": {
        "payload_sha256": "da716d2eb232b0e6008146267af7309ebf16313428067f79d368d3658c96206c",
        "task_sha256": "5bd865203095e97f81ab05ffd46f9bf5e278624787f76a89d204c0fb1cbc7f61",
        "specification_sha256": "ab73db096ec9ef9f585c7754a2ccd5198ce57c72d637812652e92243200d696a",
        "qualification_sha256": "9aca0965cd021324d82ac95796786b6f182fdaec12eced32aae47443a3bcc6e9"
      },
      "configuration_review": {
        "schema": "standalone_parameter_header_directives_v1",
        "golden": {
          "schema": "standalone_parameter_header_directives_v1",
          "top": "pcie_us_axil_master",
          "defines": [],
          "parameters": "retained defaults",
          "source_sha256": "8c38c63c02c2fae91b80b00e7a0d5c7d5133fdb06d25c8b60ed98c708d749ab4",
          "prepared_sha256": "f5a7831ab82578453497e19305fdffa2c97aff0f9476653ad5c72bd4306c8189",
          "directives": [
            "`resetall",
            "`timescale 1ns / 1ps",
            "`default_nettype none",
            "`resetall"
          ],
          "parameter_header": {
            "syntax_kind": "ParameterPortList",
            "hash_byte_offset": 1216,
            "sha256": "65fb44e183443103a330668e614aefe52e84f6b648299143ba6678abef173364"
          },
          "original_source_elaborated": true,
          "functional_macros_external_includes_and_nonheader_hashes_rejected": true
        },
        "buggy": {
          "schema": "standalone_parameter_header_directives_v1",
          "top": "pcie_us_axil_master",
          "defines": [],
          "parameters": "retained defaults",
          "source_sha256": "28cfd8e255d10455f71c026baa3d5d059536692870afe540193725f657c1b8ae",
          "prepared_sha256": "47ef47935b086bf588e18344cccfd26e93db97091278f53eb17da98894db873f",
          "directives": [
            "`resetall",
            "`timescale 1ns / 1ps",
            "`default_nettype none",
            "`resetall"
          ],
          "parameter_header": {
            "syntax_kind": "ParameterPortList",
            "hash_byte_offset": 1216,
            "sha256": "65fb44e183443103a330668e614aefe52e84f6b648299143ba6678abef173364"
          },
          "original_source_elaborated": true,
          "functional_macros_external_includes_and_nonheader_hashes_rejected": true
        }
      }
    },
    "mutant_preprocessing": {
      "input_sha256": "28cfd8e255d10455f71c026baa3d5d059536692870afe540193725f657c1b8ae",
      "preprocessed_sha256": "47ef47935b086bf588e18344cccfd26e93db97091278f53eb17da98894db873f",
      "preprocessor_version": "11.0.0",
      "defines": [],
      "ports": {
        "clk": {
          "direction": "input",
          "width": 1
        },
        "rst": {
          "direction": "input",
          "width": 1
        },
        "s_axis_cq_tdata": {
          "direction": "input",
          "width": 256
        },
        "s_axis_cq_tkeep": {
          "direction": "input",
          "width": 8
        },
        "s_axis_cq_tvalid": {
          "direction": "input",
          "width": 1
        },
        "s_axis_cq_tready": {
          "direction": "output",
          "width": 1
        },
        "s_axis_cq_tlast": {
          "direction": "input",
          "width": 1
        },
        "s_axis_cq_tuser": {
          "direction": "input",
          "width": 85
        },
        "m_axis_cc_tdata": {
          "direction": "output",
          "width": 256
        },
        "m_axis_cc_tkeep": {
          "direction": "output",
          "width": 8
        },
        "m_axis_cc_tvalid": {
          "direction": "output",
          "width": 1
        },
        "m_axis_cc_tready": {
          "direction": "input",
          "width": 1
        },
        "m_axis_cc_tlast": {
          "direction": "output",
          "width": 1
        },
        "m_axis_cc_tuser": {
          "direction": "output",
          "width": 33
        },
        "m_axil_awaddr": {
          "direction": "output",
          "width": 64
        },
        "m_axil_awprot": {
          "direction": "output",
          "width": 3
        },
        "m_axil_awvalid": {
          "direction": "output",
          "width": 1
        },
        "m_axil_awready": {
          "direction": "input",
          "width": 1
        },
        "m_axil_wdata": {
          "direction": "output",
          "width": 32
        },
        "m_axil_wstrb": {
          "direction": "output",
          "width": 4
        },
        "m_axil_wvalid": {
          "direction": "output",
          "width": 1
        },
        "m_axil_wready": {
          "direction": "input",
          "width": 1
        },
        "m_axil_bresp": {
          "direction": "input",
          "width": 2
        },
        "m_axil_bvalid": {
          "direction": "input",
          "width": 1
        },
        "m_axil_bready": {
          "direction": "output",
          "width": 1
        },
        "m_axil_araddr": {
          "direction": "output",
          "width": 64
        },
        "m_axil_arprot": {
          "direction": "output",
          "width": 3
        },
        "m_axil_arvalid": {
          "direction": "output",
          "width": 1
        },
        "m_axil_arready": {
          "direction": "input",
          "width": 1
        },
        "m_axil_rdata": {
          "direction": "input",
          "width": 32
        },
        "m_axil_rresp": {
          "direction": "input",
          "width": 2
        },
        "m_axil_rvalid": {
          "direction": "input",
          "width": 1
        },
        "m_axil_rready": {
          "direction": "output",
          "width": 1
        },
        "completer_id": {
          "direction": "input",
          "width": 16
        },
        "completer_id_enable": {
          "direction": "input",
          "width": 1
        },
        "status_error_cor": {
          "direction": "output",
          "width": 1
        },
        "status_error_uncor": {
          "direction": "output",
          "width": 1
        }
      }
    },
    "source_state_bits": 752,
    "source_known_initial_bits": 752
  },
  "t3.1.review.04a153d68ecac50adaf54a20": {
    "task_id": "3.1",
    "case_id": "t3.1.review.04a153d68ecac50adaf54a20",
    "browser_id": "3.1-00040",
    "payload_manifest": "benchmark/module-level/debugging/direct/task-3.1/payloads/3.1-00040.json",
    "payload_sha256": "01e945ea9ed8861d60eef63d782fd500d4004f4d074ae9a8056b4e12fe4232aa",
    "source_binding": {
      "source_asset": "benchmark/assets/8c38c63c02c2fae91b80b00e7a0d5c7d5133fdb06d25c8b60ed98c708d749ab4.txt",
      "source_sha256": "8c38c63c02c2fae91b80b00e7a0d5c7d5133fdb06d25c8b60ed98c708d749ab4",
      "preprocessed_sha256": "f5a7831ab82578453497e19305fdffa2c97aff0f9476653ad5c72bd4306c8189",
      "defines": [],
      "parameters": "retained defaults",
      "buggy_asset": "benchmark/assets/aafb0ad23947876f9fcb9645a2aee869ec38294156dbe9ef25027aaa8bfe728c.txt",
      "buggy_sha256": "aafb0ad23947876f9fcb9645a2aee869ec38294156dbe9ef25027aaa8bfe728c",
      "task_protocol": {
        "payload_sha256": "01e945ea9ed8861d60eef63d782fd500d4004f4d074ae9a8056b4e12fe4232aa",
        "task_sha256": "5bd865203095e97f81ab05ffd46f9bf5e278624787f76a89d204c0fb1cbc7f61",
        "specification_sha256": "ab73db096ec9ef9f585c7754a2ccd5198ce57c72d637812652e92243200d696a",
        "qualification_sha256": "7734ac9cdff3f52a9592acaf6afc55c98dfbe7e1414bb471a9728459cee9f56b"
      },
      "configuration_review": {
        "schema": "standalone_parameter_header_directives_v1",
        "golden": {
          "schema": "standalone_parameter_header_directives_v1",
          "top": "pcie_us_axil_master",
          "defines": [],
          "parameters": "retained defaults",
          "source_sha256": "8c38c63c02c2fae91b80b00e7a0d5c7d5133fdb06d25c8b60ed98c708d749ab4",
          "prepared_sha256": "f5a7831ab82578453497e19305fdffa2c97aff0f9476653ad5c72bd4306c8189",
          "directives": [
            "`resetall",
            "`timescale 1ns / 1ps",
            "`default_nettype none",
            "`resetall"
          ],
          "parameter_header": {
            "syntax_kind": "ParameterPortList",
            "hash_byte_offset": 1216,
            "sha256": "65fb44e183443103a330668e614aefe52e84f6b648299143ba6678abef173364"
          },
          "original_source_elaborated": true,
          "functional_macros_external_includes_and_nonheader_hashes_rejected": true
        },
        "buggy": {
          "schema": "standalone_parameter_header_directives_v1",
          "top": "pcie_us_axil_master",
          "defines": [],
          "parameters": "retained defaults",
          "source_sha256": "aafb0ad23947876f9fcb9645a2aee869ec38294156dbe9ef25027aaa8bfe728c",
          "prepared_sha256": "e1feb25ef47d1384daabc47e70d79170e29ab4eb2dcc9bb422ccd3cec11621bb",
          "directives": [
            "`resetall",
            "`timescale 1ns / 1ps",
            "`default_nettype none",
            "`resetall"
          ],
          "parameter_header": {
            "syntax_kind": "ParameterPortList",
            "hash_byte_offset": 1216,
            "sha256": "65fb44e183443103a330668e614aefe52e84f6b648299143ba6678abef173364"
          },
          "original_source_elaborated": true,
          "functional_macros_external_includes_and_nonheader_hashes_rejected": true
        }
      }
    },
    "mutant_preprocessing": {
      "input_sha256": "aafb0ad23947876f9fcb9645a2aee869ec38294156dbe9ef25027aaa8bfe728c",
      "preprocessed_sha256": "e1feb25ef47d1384daabc47e70d79170e29ab4eb2dcc9bb422ccd3cec11621bb",
      "preprocessor_version": "11.0.0",
      "defines": [],
      "ports": {
        "clk": {
          "direction": "input",
          "width": 1
        },
        "rst": {
          "direction": "input",
          "width": 1
        },
        "s_axis_cq_tdata": {
          "direction": "input",
          "width": 256
        },
        "s_axis_cq_tkeep": {
          "direction": "input",
          "width": 8
        },
        "s_axis_cq_tvalid": {
          "direction": "input",
          "width": 1
        },
        "s_axis_cq_tready": {
          "direction": "output",
          "width": 1
        },
        "s_axis_cq_tlast": {
          "direction": "input",
          "width": 1
        },
        "s_axis_cq_tuser": {
          "direction": "input",
          "width": 85
        },
        "m_axis_cc_tdata": {
          "direction": "output",
          "width": 256
        },
        "m_axis_cc_tkeep": {
          "direction": "output",
          "width": 8
        },
        "m_axis_cc_tvalid": {
          "direction": "output",
          "width": 1
        },
        "m_axis_cc_tready": {
          "direction": "input",
          "width": 1
        },
        "m_axis_cc_tlast": {
          "direction": "output",
          "width": 1
        },
        "m_axis_cc_tuser": {
          "direction": "output",
          "width": 33
        },
        "m_axil_awaddr": {
          "direction": "output",
          "width": 64
        },
        "m_axil_awprot": {
          "direction": "output",
          "width": 3
        },
        "m_axil_awvalid": {
          "direction": "output",
          "width": 1
        },
        "m_axil_awready": {
          "direction": "input",
          "width": 1
        },
        "m_axil_wdata": {
          "direction": "output",
          "width": 32
        },
        "m_axil_wstrb": {
          "direction": "output",
          "width": 4
        },
        "m_axil_wvalid": {
          "direction": "output",
          "width": 1
        },
        "m_axil_wready": {
          "direction": "input",
          "width": 1
        },
        "m_axil_bresp": {
          "direction": "input",
          "width": 2
        },
        "m_axil_bvalid": {
          "direction": "input",
          "width": 1
        },
        "m_axil_bready": {
          "direction": "output",
          "width": 1
        },
        "m_axil_araddr": {
          "direction": "output",
          "width": 64
        },
        "m_axil_arprot": {
          "direction": "output",
          "width": 3
        },
        "m_axil_arvalid": {
          "direction": "output",
          "width": 1
        },
        "m_axil_arready": {
          "direction": "input",
          "width": 1
        },
        "m_axil_rdata": {
          "direction": "input",
          "width": 32
        },
        "m_axil_rresp": {
          "direction": "input",
          "width": 2
        },
        "m_axil_rvalid": {
          "direction": "input",
          "width": 1
        },
        "m_axil_rready": {
          "direction": "output",
          "width": 1
        },
        "completer_id": {
          "direction": "input",
          "width": 16
        },
        "completer_id_enable": {
          "direction": "input",
          "width": 1
        },
        "status_error_cor": {
          "direction": "output",
          "width": 1
        },
        "status_error_uncor": {
          "direction": "output",
          "width": 1
        }
      }
    },
    "source_state_bits": 752,
    "source_known_initial_bits": 752
  },
  "t3.1.review.0d36b08ba9e88b46e1470a4b": {
    "task_id": "3.1",
    "case_id": "t3.1.review.0d36b08ba9e88b46e1470a4b",
    "browser_id": "3.1-00083",
    "payload_manifest": "benchmark/module-level/debugging/direct/task-3.1/payloads/3.1-00083.json",
    "payload_sha256": "5ac0aedec86ba48e385f9eaa8eafdbefce70185f16f1c189e9c1aaf39bd48a87",
    "source_binding": {
      "source_asset": "benchmark/assets/8c38c63c02c2fae91b80b00e7a0d5c7d5133fdb06d25c8b60ed98c708d749ab4.txt",
      "source_sha256": "8c38c63c02c2fae91b80b00e7a0d5c7d5133fdb06d25c8b60ed98c708d749ab4",
      "preprocessed_sha256": "f5a7831ab82578453497e19305fdffa2c97aff0f9476653ad5c72bd4306c8189",
      "defines": [],
      "parameters": "retained defaults",
      "buggy_asset": "benchmark/assets/bcdae4d5cc3ffd3d3ced1e344dd854c27775e66c98adbc8af4935ae73f259d86.txt",
      "buggy_sha256": "bcdae4d5cc3ffd3d3ced1e344dd854c27775e66c98adbc8af4935ae73f259d86",
      "task_protocol": {
        "payload_sha256": "5ac0aedec86ba48e385f9eaa8eafdbefce70185f16f1c189e9c1aaf39bd48a87",
        "task_sha256": "5bd865203095e97f81ab05ffd46f9bf5e278624787f76a89d204c0fb1cbc7f61",
        "specification_sha256": "ab73db096ec9ef9f585c7754a2ccd5198ce57c72d637812652e92243200d696a",
        "qualification_sha256": "1cb245f0d1b5fb1fb067b1eeb1f6c0d5086afb4b9dba936bbbea52d717221086"
      },
      "configuration_review": {
        "schema": "standalone_parameter_header_directives_v1",
        "golden": {
          "schema": "standalone_parameter_header_directives_v1",
          "top": "pcie_us_axil_master",
          "defines": [],
          "parameters": "retained defaults",
          "source_sha256": "8c38c63c02c2fae91b80b00e7a0d5c7d5133fdb06d25c8b60ed98c708d749ab4",
          "prepared_sha256": "f5a7831ab82578453497e19305fdffa2c97aff0f9476653ad5c72bd4306c8189",
          "directives": [
            "`resetall",
            "`timescale 1ns / 1ps",
            "`default_nettype none",
            "`resetall"
          ],
          "parameter_header": {
            "syntax_kind": "ParameterPortList",
            "hash_byte_offset": 1216,
            "sha256": "65fb44e183443103a330668e614aefe52e84f6b648299143ba6678abef173364"
          },
          "original_source_elaborated": true,
          "functional_macros_external_includes_and_nonheader_hashes_rejected": true
        },
        "buggy": {
          "schema": "standalone_parameter_header_directives_v1",
          "top": "pcie_us_axil_master",
          "defines": [],
          "parameters": "retained defaults",
          "source_sha256": "bcdae4d5cc3ffd3d3ced1e344dd854c27775e66c98adbc8af4935ae73f259d86",
          "prepared_sha256": "b35116d0cf5f706921ff4d49661f568a3bc1ad1d2ba917c0fd05712a77f0ef20",
          "directives": [
            "`resetall",
            "`timescale 1ns / 1ps",
            "`default_nettype none",
            "`resetall"
          ],
          "parameter_header": {
            "syntax_kind": "ParameterPortList",
            "hash_byte_offset": 1216,
            "sha256": "65fb44e183443103a330668e614aefe52e84f6b648299143ba6678abef173364"
          },
          "original_source_elaborated": true,
          "functional_macros_external_includes_and_nonheader_hashes_rejected": true
        }
      }
    },
    "mutant_preprocessing": {
      "input_sha256": "bcdae4d5cc3ffd3d3ced1e344dd854c27775e66c98adbc8af4935ae73f259d86",
      "preprocessed_sha256": "b35116d0cf5f706921ff4d49661f568a3bc1ad1d2ba917c0fd05712a77f0ef20",
      "preprocessor_version": "11.0.0",
      "defines": [],
      "ports": {
        "clk": {
          "direction": "input",
          "width": 1
        },
        "rst": {
          "direction": "input",
          "width": 1
        },
        "s_axis_cq_tdata": {
          "direction": "input",
          "width": 256
        },
        "s_axis_cq_tkeep": {
          "direction": "input",
          "width": 8
        },
        "s_axis_cq_tvalid": {
          "direction": "input",
          "width": 1
        },
        "s_axis_cq_tready": {
          "direction": "output",
          "width": 1
        },
        "s_axis_cq_tlast": {
          "direction": "input",
          "width": 1
        },
        "s_axis_cq_tuser": {
          "direction": "input",
          "width": 85
        },
        "m_axis_cc_tdata": {
          "direction": "output",
          "width": 256
        },
        "m_axis_cc_tkeep": {
          "direction": "output",
          "width": 8
        },
        "m_axis_cc_tvalid": {
          "direction": "output",
          "width": 1
        },
        "m_axis_cc_tready": {
          "direction": "input",
          "width": 1
        },
        "m_axis_cc_tlast": {
          "direction": "output",
          "width": 1
        },
        "m_axis_cc_tuser": {
          "direction": "output",
          "width": 33
        },
        "m_axil_awaddr": {
          "direction": "output",
          "width": 64
        },
        "m_axil_awprot": {
          "direction": "output",
          "width": 3
        },
        "m_axil_awvalid": {
          "direction": "output",
          "width": 1
        },
        "m_axil_awready": {
          "direction": "input",
          "width": 1
        },
        "m_axil_wdata": {
          "direction": "output",
          "width": 32
        },
        "m_axil_wstrb": {
          "direction": "output",
          "width": 4
        },
        "m_axil_wvalid": {
          "direction": "output",
          "width": 1
        },
        "m_axil_wready": {
          "direction": "input",
          "width": 1
        },
        "m_axil_bresp": {
          "direction": "input",
          "width": 2
        },
        "m_axil_bvalid": {
          "direction": "input",
          "width": 1
        },
        "m_axil_bready": {
          "direction": "output",
          "width": 1
        },
        "m_axil_araddr": {
          "direction": "output",
          "width": 64
        },
        "m_axil_arprot": {
          "direction": "output",
          "width": 3
        },
        "m_axil_arvalid": {
          "direction": "output",
          "width": 1
        },
        "m_axil_arready": {
          "direction": "input",
          "width": 1
        },
        "m_axil_rdata": {
          "direction": "input",
          "width": 32
        },
        "m_axil_rresp": {
          "direction": "input",
          "width": 2
        },
        "m_axil_rvalid": {
          "direction": "input",
          "width": 1
        },
        "m_axil_rready": {
          "direction": "output",
          "width": 1
        },
        "completer_id": {
          "direction": "input",
          "width": 16
        },
        "completer_id_enable": {
          "direction": "input",
          "width": 1
        },
        "status_error_cor": {
          "direction": "output",
          "width": 1
        },
        "status_error_uncor": {
          "direction": "output",
          "width": 1
        }
      }
    },
    "source_state_bits": 752,
    "source_known_initial_bits": 752
  },
  "t3.1.review.0ef3e5e9f1e7b5adcf16789a": {
    "task_id": "3.1",
    "case_id": "t3.1.review.0ef3e5e9f1e7b5adcf16789a",
    "browser_id": "3.1-00092",
    "payload_manifest": "benchmark/module-level/debugging/direct/task-3.1/payloads/3.1-00092.json",
    "payload_sha256": "cd3662f0fcf908c8c4b4357096b8333692e46aa97148815a9db330488ca7346e",
    "source_binding": {
      "source_asset": "benchmark/assets/8c38c63c02c2fae91b80b00e7a0d5c7d5133fdb06d25c8b60ed98c708d749ab4.txt",
      "source_sha256": "8c38c63c02c2fae91b80b00e7a0d5c7d5133fdb06d25c8b60ed98c708d749ab4",
      "preprocessed_sha256": "f5a7831ab82578453497e19305fdffa2c97aff0f9476653ad5c72bd4306c8189",
      "defines": [],
      "parameters": "retained defaults",
      "buggy_asset": "benchmark/assets/6560312c69ff0b1886be0a13579de145e30df549540704153f9397ca459addb5.txt",
      "buggy_sha256": "6560312c69ff0b1886be0a13579de145e30df549540704153f9397ca459addb5",
      "task_protocol": {
        "payload_sha256": "cd3662f0fcf908c8c4b4357096b8333692e46aa97148815a9db330488ca7346e",
        "task_sha256": "5bd865203095e97f81ab05ffd46f9bf5e278624787f76a89d204c0fb1cbc7f61",
        "specification_sha256": "ab73db096ec9ef9f585c7754a2ccd5198ce57c72d637812652e92243200d696a",
        "qualification_sha256": "041d1ce59bb18d05cba3822f190b14a585e864d929769ab1e118282130715d13"
      },
      "configuration_review": {
        "schema": "standalone_parameter_header_directives_v1",
        "golden": {
          "schema": "standalone_parameter_header_directives_v1",
          "top": "pcie_us_axil_master",
          "defines": [],
          "parameters": "retained defaults",
          "source_sha256": "8c38c63c02c2fae91b80b00e7a0d5c7d5133fdb06d25c8b60ed98c708d749ab4",
          "prepared_sha256": "f5a7831ab82578453497e19305fdffa2c97aff0f9476653ad5c72bd4306c8189",
          "directives": [
            "`resetall",
            "`timescale 1ns / 1ps",
            "`default_nettype none",
            "`resetall"
          ],
          "parameter_header": {
            "syntax_kind": "ParameterPortList",
            "hash_byte_offset": 1216,
            "sha256": "65fb44e183443103a330668e614aefe52e84f6b648299143ba6678abef173364"
          },
          "original_source_elaborated": true,
          "functional_macros_external_includes_and_nonheader_hashes_rejected": true
        },
        "buggy": {
          "schema": "standalone_parameter_header_directives_v1",
          "top": "pcie_us_axil_master",
          "defines": [],
          "parameters": "retained defaults",
          "source_sha256": "6560312c69ff0b1886be0a13579de145e30df549540704153f9397ca459addb5",
          "prepared_sha256": "511839b195cdfbb3bb42db19c078818fa1868625056c27c7b143995e337ceed1",
          "directives": [
            "`resetall",
            "`timescale 1ns / 1ps",
            "`default_nettype none",
            "`resetall"
          ],
          "parameter_header": {
            "syntax_kind": "ParameterPortList",
            "hash_byte_offset": 1216,
            "sha256": "65fb44e183443103a330668e614aefe52e84f6b648299143ba6678abef173364"
          },
          "original_source_elaborated": true,
          "functional_macros_external_includes_and_nonheader_hashes_rejected": true
        }
      }
    },
    "mutant_preprocessing": {
      "input_sha256": "6560312c69ff0b1886be0a13579de145e30df549540704153f9397ca459addb5",
      "preprocessed_sha256": "511839b195cdfbb3bb42db19c078818fa1868625056c27c7b143995e337ceed1",
      "preprocessor_version": "11.0.0",
      "defines": [],
      "ports": {
        "clk": {
          "direction": "input",
          "width": 1
        },
        "rst": {
          "direction": "input",
          "width": 1
        },
        "s_axis_cq_tdata": {
          "direction": "input",
          "width": 256
        },
        "s_axis_cq_tkeep": {
          "direction": "input",
          "width": 8
        },
        "s_axis_cq_tvalid": {
          "direction": "input",
          "width": 1
        },
        "s_axis_cq_tready": {
          "direction": "output",
          "width": 1
        },
        "s_axis_cq_tlast": {
          "direction": "input",
          "width": 1
        },
        "s_axis_cq_tuser": {
          "direction": "input",
          "width": 85
        },
        "m_axis_cc_tdata": {
          "direction": "output",
          "width": 256
        },
        "m_axis_cc_tkeep": {
          "direction": "output",
          "width": 8
        },
        "m_axis_cc_tvalid": {
          "direction": "output",
          "width": 1
        },
        "m_axis_cc_tready": {
          "direction": "input",
          "width": 1
        },
        "m_axis_cc_tlast": {
          "direction": "output",
          "width": 1
        },
        "m_axis_cc_tuser": {
          "direction": "output",
          "width": 33
        },
        "m_axil_awaddr": {
          "direction": "output",
          "width": 64
        },
        "m_axil_awprot": {
          "direction": "output",
          "width": 3
        },
        "m_axil_awvalid": {
          "direction": "output",
          "width": 1
        },
        "m_axil_awready": {
          "direction": "input",
          "width": 1
        },
        "m_axil_wdata": {
          "direction": "output",
          "width": 32
        },
        "m_axil_wstrb": {
          "direction": "output",
          "width": 4
        },
        "m_axil_wvalid": {
          "direction": "output",
          "width": 1
        },
        "m_axil_wready": {
          "direction": "input",
          "width": 1
        },
        "m_axil_bresp": {
          "direction": "input",
          "width": 2
        },
        "m_axil_bvalid": {
          "direction": "input",
          "width": 1
        },
        "m_axil_bready": {
          "direction": "output",
          "width": 1
        },
        "m_axil_araddr": {
          "direction": "output",
          "width": 64
        },
        "m_axil_arprot": {
          "direction": "output",
          "width": 3
        },
        "m_axil_arvalid": {
          "direction": "output",
          "width": 1
        },
        "m_axil_arready": {
          "direction": "input",
          "width": 1
        },
        "m_axil_rdata": {
          "direction": "input",
          "width": 32
        },
        "m_axil_rresp": {
          "direction": "input",
          "width": 2
        },
        "m_axil_rvalid": {
          "direction": "input",
          "width": 1
        },
        "m_axil_rready": {
          "direction": "output",
          "width": 1
        },
        "completer_id": {
          "direction": "input",
          "width": 16
        },
        "completer_id_enable": {
          "direction": "input",
          "width": 1
        },
        "status_error_cor": {
          "direction": "output",
          "width": 1
        },
        "status_error_uncor": {
          "direction": "output",
          "width": 1
        }
      }
    },
    "source_state_bits": 752,
    "source_known_initial_bits": 752
  },
  "t3.1.review.7488ed09537491f014a6fab8": {
    "task_id": "3.1",
    "case_id": "t3.1.review.7488ed09537491f014a6fab8",
    "browser_id": "3.1-00281",
    "payload_manifest": "benchmark/module-level/debugging/direct/task-3.1/payloads/3.1-00281.json",
    "payload_sha256": "1cc761d0883843444c34142a5bdf628664e70be1c9b242926423359573c8cf4d",
    "source_binding": {
      "source_asset": "benchmark/assets/8c38c63c02c2fae91b80b00e7a0d5c7d5133fdb06d25c8b60ed98c708d749ab4.txt",
      "source_sha256": "8c38c63c02c2fae91b80b00e7a0d5c7d5133fdb06d25c8b60ed98c708d749ab4",
      "preprocessed_sha256": "f5a7831ab82578453497e19305fdffa2c97aff0f9476653ad5c72bd4306c8189",
      "defines": [],
      "parameters": "retained defaults",
      "buggy_asset": "benchmark/assets/a8fdbadd0de2738731c66ee964a4495711df45fd575224ea8693131122beb998.txt",
      "buggy_sha256": "a8fdbadd0de2738731c66ee964a4495711df45fd575224ea8693131122beb998",
      "task_protocol": {
        "payload_sha256": "1cc761d0883843444c34142a5bdf628664e70be1c9b242926423359573c8cf4d",
        "task_sha256": "5bd865203095e97f81ab05ffd46f9bf5e278624787f76a89d204c0fb1cbc7f61",
        "specification_sha256": "ab73db096ec9ef9f585c7754a2ccd5198ce57c72d637812652e92243200d696a",
        "qualification_sha256": "546e0d5743b296f445f17bcdeb90f57f226c8e93bf48b2f4310553e35484e6bb"
      },
      "configuration_review": {
        "schema": "standalone_parameter_header_directives_v1",
        "golden": {
          "schema": "standalone_parameter_header_directives_v1",
          "top": "pcie_us_axil_master",
          "defines": [],
          "parameters": "retained defaults",
          "source_sha256": "8c38c63c02c2fae91b80b00e7a0d5c7d5133fdb06d25c8b60ed98c708d749ab4",
          "prepared_sha256": "f5a7831ab82578453497e19305fdffa2c97aff0f9476653ad5c72bd4306c8189",
          "directives": [
            "`resetall",
            "`timescale 1ns / 1ps",
            "`default_nettype none",
            "`resetall"
          ],
          "parameter_header": {
            "syntax_kind": "ParameterPortList",
            "hash_byte_offset": 1216,
            "sha256": "65fb44e183443103a330668e614aefe52e84f6b648299143ba6678abef173364"
          },
          "original_source_elaborated": true,
          "functional_macros_external_includes_and_nonheader_hashes_rejected": true
        },
        "buggy": {
          "schema": "standalone_parameter_header_directives_v1",
          "top": "pcie_us_axil_master",
          "defines": [],
          "parameters": "retained defaults",
          "source_sha256": "a8fdbadd0de2738731c66ee964a4495711df45fd575224ea8693131122beb998",
          "prepared_sha256": "2daf1c49c7d418fbd8e92aa24fd9f7e1e26cdde0e21e49ef2b7d18e050508b73",
          "directives": [
            "`resetall",
            "`timescale 1ns / 1ps",
            "`default_nettype none",
            "`resetall"
          ],
          "parameter_header": {
            "syntax_kind": "ParameterPortList",
            "hash_byte_offset": 1216,
            "sha256": "65fb44e183443103a330668e614aefe52e84f6b648299143ba6678abef173364"
          },
          "original_source_elaborated": true,
          "functional_macros_external_includes_and_nonheader_hashes_rejected": true
        }
      }
    },
    "mutant_preprocessing": {
      "input_sha256": "a8fdbadd0de2738731c66ee964a4495711df45fd575224ea8693131122beb998",
      "preprocessed_sha256": "2daf1c49c7d418fbd8e92aa24fd9f7e1e26cdde0e21e49ef2b7d18e050508b73",
      "preprocessor_version": "11.0.0",
      "defines": [],
      "ports": {
        "clk": {
          "direction": "input",
          "width": 1
        },
        "rst": {
          "direction": "input",
          "width": 1
        },
        "s_axis_cq_tdata": {
          "direction": "input",
          "width": 256
        },
        "s_axis_cq_tkeep": {
          "direction": "input",
          "width": 8
        },
        "s_axis_cq_tvalid": {
          "direction": "input",
          "width": 1
        },
        "s_axis_cq_tready": {
          "direction": "output",
          "width": 1
        },
        "s_axis_cq_tlast": {
          "direction": "input",
          "width": 1
        },
        "s_axis_cq_tuser": {
          "direction": "input",
          "width": 85
        },
        "m_axis_cc_tdata": {
          "direction": "output",
          "width": 256
        },
        "m_axis_cc_tkeep": {
          "direction": "output",
          "width": 8
        },
        "m_axis_cc_tvalid": {
          "direction": "output",
          "width": 1
        },
        "m_axis_cc_tready": {
          "direction": "input",
          "width": 1
        },
        "m_axis_cc_tlast": {
          "direction": "output",
          "width": 1
        },
        "m_axis_cc_tuser": {
          "direction": "output",
          "width": 33
        },
        "m_axil_awaddr": {
          "direction": "output",
          "width": 64
        },
        "m_axil_awprot": {
          "direction": "output",
          "width": 3
        },
        "m_axil_awvalid": {
          "direction": "output",
          "width": 1
        },
        "m_axil_awready": {
          "direction": "input",
          "width": 1
        },
        "m_axil_wdata": {
          "direction": "output",
          "width": 32
        },
        "m_axil_wstrb": {
          "direction": "output",
          "width": 4
        },
        "m_axil_wvalid": {
          "direction": "output",
          "width": 1
        },
        "m_axil_wready": {
          "direction": "input",
          "width": 1
        },
        "m_axil_bresp": {
          "direction": "input",
          "width": 2
        },
        "m_axil_bvalid": {
          "direction": "input",
          "width": 1
        },
        "m_axil_bready": {
          "direction": "output",
          "width": 1
        },
        "m_axil_araddr": {
          "direction": "output",
          "width": 64
        },
        "m_axil_arprot": {
          "direction": "output",
          "width": 3
        },
        "m_axil_arvalid": {
          "direction": "output",
          "width": 1
        },
        "m_axil_arready": {
          "direction": "input",
          "width": 1
        },
        "m_axil_rdata": {
          "direction": "input",
          "width": 32
        },
        "m_axil_rresp": {
          "direction": "input",
          "width": 2
        },
        "m_axil_rvalid": {
          "direction": "input",
          "width": 1
        },
        "m_axil_rready": {
          "direction": "output",
          "width": 1
        },
        "completer_id": {
          "direction": "input",
          "width": 16
        },
        "completer_id_enable": {
          "direction": "input",
          "width": 1
        },
        "status_error_cor": {
          "direction": "output",
          "width": 1
        },
        "status_error_uncor": {
          "direction": "output",
          "width": 1
        }
      }
    },
    "source_state_bits": 752,
    "source_known_initial_bits": 752
  }
}
''')


def validate(package):
    if package.get('task_id') != '3.1':
        return _validate_parent(package)
    expected = DEBUG_CASES.get(package.get('case_id'))
    if (expected is None
            or package.get('browser_id') != expected['browser_id']
            or package.get('payload_manifest') != expected['payload_manifest']
            or package.get('payload_sha256') != expected['payload_sha256']
            or package.get('top') != 'pcie_us_axil_master'
            or package.get('source_binding') != expected['source_binding']
            or package.get('defines') != []
            or package.get('known_history_alias_contract') != CONTRACT
            or package.get('proof_mode') != 'complete_event_transition_sec'
            or package.get('event_contract', {}).get('profile') != 'complete_event_transition_sec_v1'
            or package['event_contract'].get('source_state_bits') != 752
            or package['event_contract'].get('source_known_initial_bits') != 752
            or package['event_contract'].get('reset_assumptions') != []
            or package['event_contract'].get('clock_constraints') != []
            or any(name in package for name in (
                'source_context', 'project_repair_contract', 'project_completion_contract',
                'ansi_port_frontend_contract', 'declaration_frontend_contract',
                'constant_initialization_contract', 'declared_local_state_contract',
                'state_admission_profile'))):
        raise ValueError('PCIe debugging requires its exact original task/source/default/history certificate')
    evidence = package.get('control_evidence', {}).get('retained_mutant_verified', {})
    if (evidence.get('mutant_sha256') != expected['source_binding']['buggy_sha256']
            or set(evidence.get('receipts', {})) != {'open_source', 'commercial'}):
        raise ValueError('Both actual retained-mutant proof receipts are required')
