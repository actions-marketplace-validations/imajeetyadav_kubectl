# kubectl

GitHub Action to manage a Kubernetes cluster. Supporting Linux, macOS, and Windows.

## Features
- **Multi-platform**: Supports Linux, macOS, and Windows runners.
- **Architecture**: Supports both x86_64 and ARM64.

- **Ease of use**: Automatically installs the latest or specified version of `kubectl`.

## Usage
To use this action, add the following step to your GitHub Action workflow:
```yaml
- uses: imajeetyadav/kubectl@v2
  with:
    version: v1.28.0 # optional, defaults to latest
- run: kubectl get pods
```

## Authors

Created and maintained by [Ajeet Yadav](mailto:ajeet@codingprotocols.com)

