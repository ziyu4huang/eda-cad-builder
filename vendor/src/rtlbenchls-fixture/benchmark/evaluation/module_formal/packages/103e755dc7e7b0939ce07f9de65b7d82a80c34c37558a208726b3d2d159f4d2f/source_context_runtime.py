#!/usr/bin/env python3
"""Compile submitted top RTL with separately preprocessed immutable context."""

import hashlib
from pathlib import Path

import artifacts


SCHEMA = 'rtl_benchls.immutable_source_context.v1'


def sha(contents):
    return hashlib.sha256(contents).hexdigest()


def syntax_tree(sv, text, defines, name, manager):
    options = sv.parsing.PreprocessorOptions()
    options.predefines = defines
    return sv.syntax.SyntaxTree.fromText(text, manager, name=name,
                                         options=sv.Bag([options]))


def module_names(tree):
    names = []

    def visit(node):
        if str(node.kind).rsplit('.', 1)[-1] == 'ModuleDeclaration':
            names.append(str(node.header.name).strip())

    tree.root.visit(visit)
    return names


def context_trees(package, folder, sv, manager):
    context = package['source_context']
    if context['schema'] != SCHEMA or context['defines'] != package['defines']:
        raise ValueError('Immutable context schema or macro configuration differs')
    if context['policy'] != 'immutable_dependency_rtl':
        raise ValueError('Unsupported dependency-context policy')
    models = context['models']
    if not models or len(models) > 32:
        raise ValueError('Use one to 32 reviewed dependency declarations')
    names, paths = set(), set()
    trees = []
    for model in models:
        name, relative = model['module'], model['path']
        if name == package['top'] or name in names or relative in paths:
            raise ValueError('Context namespaces/paths collide with the frozen top or another model')
        names.add(name)
        paths.add(relative)
        path = artifacts.safe_path(folder, relative)
        contents = path.read_bytes()
        if (sha(contents) != model['sha256']
                or package['files'][relative]['sha256'] != model['sha256']):
            raise ValueError('Immutable dependency source differs: ' + name)
        text = contents.decode('utf-8')
        # Context must be self-contained and portable; additional dependencies
        # belong in the explicit model list, rather than ambient include paths.
        import re
        if re.search(r'`\s*include\b', text):
            raise ValueError('Context includes require explicit retained dependency files')
        tree = syntax_tree(sv, text, package['defines'], relative, manager)
        if any(item.isError() for item in tree.diagnostics) or module_names(tree) != [name]:
            raise ValueError('Dependency file is not its single declared module: ' + name)
        trees.append(tree)
    return trees, names


def expand(source, package, folder, sv, *, error_class=ValueError):
    """Check original AST semantics before printing an expanded proof source.

    Each tree has a separate preprocessor. Submission macros cannot alter the
    fixed context. Semantic checks precede directive removal, preserving such
    constraints as `default_nettype none` in the submitted source.
    """
    manager = sv.SourceManager()
    trees, protected = context_trees(package, folder, sv, manager)
    contents = source.read_bytes()
    top_tree = syntax_tree(sv, contents.decode('utf-8'), package['defines'], 'submission.sv', manager)
    if protected & set(module_names(top_tree)):
        raise error_class('Submitted RTL redefines an immutable dependency module')
    options = sv.ast.CompilationOptions()
    options.topModules = {package['top']}
    compilation = sv.ast.Compilation(sv.Bag([options]))
    for tree in [top_tree, *trees]:
        compilation.addSyntaxTree(tree)
    roots = compilation.getRoot().topInstances
    errors = [str(item.code) for item in compilation.getAllDiagnostics()
              if item.isError() or 'PortWidth' in str(item.code)]
    if errors or len(roots) != 1:
        raise error_class('Closed source/interface elaboration failed: ' + ', '.join(sorted(set(errors))))
    texts = []
    for tree in [top_tree, *trees]:
        printer = sv.syntax.SyntaxPrinter(tree.sourceManager)
        printer.setExpandIncludes(True).setExpandMacros(True).setIncludeDirectives(False)
        printer.setIncludeComments(True)
        printer.print(tree)
        texts.append(printer.str())
    combined = '\n'.join(texts)
    binding = {
        'input_sha256': sha(contents), 'expanded_sha256': sha(combined.encode()),
        'models': {model['module']: model['sha256'] for model in package['source_context']['models']},
        'defines': package['defines'], 'context_preprocessed_independently': True,
    }
    return combined, binding
