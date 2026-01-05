FROM debian:stable-slim
RUN apt update && apt install -y net-tools openssh-server iputils-ping wget curl iproute2 sudo
RUN useradd ligolo && mkdir -p /home/ligolo && chown ligolo:ligolo /home/ligolo
RUN echo "ligolo:ligolo" | chpasswd
RUN mkdir -p /opt/tools/ligolo/arm64 && mkdir -p /opt/tools/ligolo/amd64
# Download Ligolo-ng binaries for arm64 architecture
RUN wget -O /opt/tools/ligolo/arm64/ligolo-ng_client_0.8.2_linux_arm64.tar.gz https://github.com/nicocha30/ligolo-ng/releases/download/v0.8.2/ligolo-ng_agent_0.8.2_linux_arm64.tar.gz
RUN tar -xvzf /opt/tools/ligolo/arm64/ligolo-ng_client_0.8.2_linux_arm64.tar.gz -C /opt/tools/ligolo/arm64/ \
&& rm /opt/tools/ligolo/arm64/LICENSE && rm /opt/tools/ligolo/arm64/README.md \
&& rm /opt/tools/ligolo/arm64/ligolo-ng_client_0.8.2_linux_arm64.tar.gz
# Download Ligolo-ng binaries for amd64 architecture
RUN wget -O /opt/tools/ligolo/amd64/ligolo-ng_client_0.8.2_linux_amd64.tar.gz https://github.com/nicocha30/ligolo-ng/releases/download/v0.8.2/ligolo-ng_agent_0.8.2_linux_amd64.tar.gz
RUN tar -xvzf /opt/tools/ligolo/amd64/ligolo-ng_client_0.8.2_linux_amd64.tar.gz -C /opt/tools/ligolo/amd64/ \
&& rm /opt/tools/ligolo/amd64/LICENSE && rm /opt/tools/ligolo/amd64/README.md \
&& rm /opt/tools/ligolo/amd64/ligolo-ng_client_0.8.2_linux_amd64.tar.gz
EXPOSE 22
ENV PATH="/usr/sbin/:${PATH}"
CMD ["/usr/sbin/sshd","-D"]