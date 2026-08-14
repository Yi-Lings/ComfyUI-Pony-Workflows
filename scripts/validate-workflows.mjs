import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const repositoryRoot = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const workflowRoot = path.join(repositoryRoot, 'workflows');

function listJsonFiles(directory) {
    return fs.readdirSync(directory, { withFileTypes: true }).flatMap((entry) => {
        const entryPath = path.join(directory, entry.name);
        return entry.isDirectory() ? listJsonFiles(entryPath) : entry.name.endsWith('.json') ? [entryPath] : [];
    });
}

function validateUiWorkflow(filePath, workflow) {
    const nodes = new Map((workflow.nodes || []).map((node) => [node.id, node]));
    const links = new Map((workflow.links || []).map((link) => [link[0], link]));

    for (const link of links.values()) {
        if (!nodes.has(link[1]) || !nodes.has(link[3])) {
            throw new Error(filePath + ': link ' + link[0] + ' references a missing node');
        }
    }

    for (const node of nodes.values()) {
        for (const input of node.inputs || []) {
            if (input.link !== null && input.link !== undefined && !links.has(input.link)) {
                throw new Error(filePath + ': node ' + node.id + ' has a missing input link');
            }
        }

        for (const output of node.outputs || []) {
            for (const linkId of output.links || []) {
                if (!links.has(linkId)) {
                    throw new Error(filePath + ': node ' + node.id + ' has a missing output link');
                }
            }
        }
    }

    return nodes.size + ' nodes, ' + links.size + ' links';
}

function validateApiWorkflow(filePath, workflow) {
    const nodeIds = new Set(Object.keys(workflow));

    for (const [nodeId, node] of Object.entries(workflow)) {
        if (!node || typeof node.class_type !== 'string' || !node.inputs) {
            throw new Error(filePath + ': API node ' + nodeId + ' is malformed');
        }

        for (const value of Object.values(node.inputs)) {
            if (Array.isArray(value) && value.length === 2 && typeof value[0] === 'string' && !nodeIds.has(value[0])) {
                throw new Error(filePath + ': API node ' + nodeId + ' references missing node ' + value[0]);
            }
        }
    }

    return nodeIds.size + ' API nodes';
}

const files = listJsonFiles(workflowRoot);
for (const filePath of files) {
    const workflow = JSON.parse(fs.readFileSync(filePath, 'utf8').replace(/^\uFEFF/, ''));
    const summary = Array.isArray(workflow.nodes)
        ? validateUiWorkflow(filePath, workflow)
        : validateApiWorkflow(filePath, workflow);
    console.log('[OK] ' + path.relative(repositoryRoot, filePath) + ': ' + summary);
}

console.log('[OK] Validated ' + files.length + ' workflow files.');
