# Ligolo-ng Double Pivoting Demo
[Ligolo-ng](https://github.com/nicocha30/ligolo-ng) is a popular tool often used in penetration tests to handle tunneling/pivoting. This repo contains everything you need to quickly standup a mini-lab environment to understand how to use it for single and double pivots along with instructions on how to configure the tool. The goal is to give users who are new to the tool a quick, easy way to experiment and get comfortable running ligolo without needing to compromise any hosts.

## Prerequsites
1. [Docker](https://www.docker.com/) (For kali users, see: https://www.kali.org/docs/containers/installing-docker-on-kali/)
2. A copy of [ligolo-ng](https://github.com/nicocha30/ligolo-ng/releases) that matches your system architecture. Download and extract the files to a directory of your choosing.
At the time of writing, the most recent release is 0.8.2. This is the current agent version included in the lab containers.

## Walkthrough steps (Quick Version)
This is a basic walkthrough of the steps to run the lab on a linux system. Windows users will mostly follow the same commands but will need to adapt as necessary. Kali linux users may need to seperately install `docker-compose` depending on how they installed docker. You can do that with `sudo apt install docker-compose`. 

1. Clone this repository onto the machine you use for testing, usually your "attack VM".
2. Get a copy of [ligolo-ng](https://github.com/nicocha30/ligolo-ng/releases) that matches your system architecture. At the time of writing, the most recent release is 0.8.2. This is the current agent version included in the lab containers. 
3. Start the lab containers: ```sudo docker-compose up -d```
4. Setup your ligolo proxy on your host machine:
    - cd /path/to/downloaded/proxy/
    - ```sudo ./proxy -selfcert```
    - Create a new interface to use for the first tunnel: ```interface_create --name foothold```
5. `ssh` into the foothold host with the credentials `ligolo:ligolo`
    - ```ssh ligolo@10.0.1.10```
6. Use the agent to connect the foothold host to the proxy:
    - ```/opt/tools/ligolo/[HOST_ARCH]/agent -connect 172.16.0.1:11601 --ignore-cert &```
    - You should see the following output in the proxy terminal:
    ![agent-connected](/images/dmz-agent-connected.png)
7. Select the session, configure it, and start a tunnel:
    - Type `session` and select the only option currently available.
    ![alt text](/images/first-session-selection.png)
    - Type `autoroute` and select the internal subnet:
    ![alt text](/images/first-autoroute.png)
    - Choose "Use an existing one" when prompted for which interface to use. Find `foothold` and select it.
    - Choose "y" and press enter when prompted to start the tunnel.
8. Open a new tab/window/pane and scan the internal network for live hosts. You should see 5 in total (DMZ + 4 others).
    - ```sudo nmap -sP --unprivileged 10.0.2.0/24```
9. Prepare the proxy for the second tunnel by adding a listener to the connected agent and creating a new interface. In the proxy terminal, run:
    - ```listener_add --addr 0.0.0.0:11601 --to 127.0.0.1:11601 --tcp```
    - ```interface_create --name internal_net```
10. `ssh` into the internal pivot host with the credentials `ligolo:ligolo`:
    - `ssh ligolo@10.0.2.50`
11. Start the agent on the internal pivot host and connect it to the agent running on the foothold server:
    - ```/opt/tools/ligolo/[HOST_ARCH]/agent 10.0.2.10:11601 --ignore-cert &```
12. Select the new session, configure it, and start the second tunnel:
    - Type `session` and select session #2
    ![alt text](/images/second-session-selection.png)
    - Type `autoroute` and select the protected internal subnet:
    ![alt text](/images/second-autoroute.png)
    - Choose "Use an existing one" when prompted for which interface to use. Find `internal_net` and select it.
    - Choose "y" and press enter when prompted to start the new tunnel.
13. Using the tab/window/pane you ran the first nmap scan from, run another scan on the protected subnet. you should see 3 in total (pivot host + 2 others).
    - ```sudo nmap -sP --unprivileged 10.0.3.0/24```
